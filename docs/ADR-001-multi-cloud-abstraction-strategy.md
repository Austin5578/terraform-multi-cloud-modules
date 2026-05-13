# ADR-001 — Multi-cloud abstraction strategy

**Status:** accepted
**Date:** 2026-02-12
**Author:** Austin Isibor

## Context

This repo provides Terraform modules for both AWS and GCP. The question we faced early on: **how do we abstract across clouds?**

Two ways most teams do this:

1. **One module per cloud, consumer picks which to invoke.** Modules diverge in shape; consumers explicitly choose.
2. **One "cloud-agnostic" module that branches internally on `var.cloud_provider`.** Single import, branching logic inside.

## Decision

**Option 1 — one module per cloud, with a consistent input contract.**

Each cloud has its own module tree (`modules/aws/*`, `modules/gcp/*`). Modules across clouds share the SAME variable names and conceptual outputs (`name`, `env`, `cidr`, `cluster_version`, `node_count`). Consumers can swap one module for another by changing the source path; the rest of the `main.tf` stays identical.

## Why not Option 2

- **Provider plugins blow up.** A "unified" module that handles both AWS and GCP forces `required_providers` to declare both, which means every consumer pulls both even when they only want one cloud. Provider download cost + state bloat compounds.
- **Branching logic becomes a maintenance tax.** Every new resource you add needs `count = var.cloud == "aws" ? 1 : 0` decoration. Reads horribly, breaks Terraform's plan diff readability, and the LSP tooling gives up.
- **GCP and AWS aren't actually equivalent at the resource level.** EKS vs GKE have different lifecycles (control plane, node group lifecycles), different secondary IP models, different IAM/RBAC paradigms. Trying to flatten them into one interface is the wrong abstraction — you end up with the worst of both clouds.

## Trade-offs of Option 1

- ✅ Module code stays clean — no branching, no `count` games
- ✅ Provider isolation — AWS module only needs `aws`, GCP only needs `google`
- ✅ Consumers know exactly what they're getting
- ⚠️ Duplicates conceptual surface (you write a VPC module twice, once per cloud)
- ⚠️ Discipline cost — keeping variable names consistent across clouds is a manual habit, not enforced by the type system

We accept the duplication. The duplication is the abstraction — it forces clarity about what's actually different.

## What this looks like in practice

```hcl
# AWS dev
module "vpc" {
  source = "../../modules/aws/vpc"
  name   = "platform"
  env    = "dev"
  cidr   = "10.10.0.0/16"
  azs    = ["us-east-1a", "us-east-1b"]
}

# GCP dev
module "network" {
  source = "../../modules/gcp/network"
  name   = "platform"
  env    = "dev"
  cidr   = "10.20.0.0/16"
  region = "us-central1"
}
```

Same `name` + `env` + `cidr` shape. The cloud-specific thing (`azs` vs `region`) leaks through because it has to — those concepts are genuinely different and pretending otherwise hides important detail.

## Revisit when

- A genuine third cloud (Azure, OCI) gets added — does the duplication scale to 3? Probably yes, but worth re-examining.
- A team adopts Terragrunt or similar wrapper layer — that's the right tool for cross-environment composition, this repo stays at the module layer.
