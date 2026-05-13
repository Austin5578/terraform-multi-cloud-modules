# ADR-002 — Terraform state backend choice

**Status:** accepted
**Date:** 2026-02-18
**Author:** Austin Isibor

## Context

The examples in this repo (`examples/dev-aws/`, `examples/dev-gcp/`) deliberately use **local state** — no `backend` block, state files land in the working directory.

Production setups need remote state with locking. The decision: how prescriptive should this repo be about that choice?

## Decision

**Examples use local state. Real use should swap in a remote backend per environment. We don't bake a default remote backend into the modules.**

## Why local state in examples

- Lowers the barrier to running the examples. Someone reading the repo can `terraform apply` without first provisioning an S3 bucket + DynamoDB table.
- Keeps the example focused on what the modules DO, not on backend bootstrapping.
- A single-user dev environment doesn't benefit from remote state anyway — local state is fine when there's no concurrent access.

## Why no default backend in the modules themselves

Backends can't take variables. You can't say `backend "s3" { bucket = var.bucket }`. So if we hardcoded a backend, every consumer would need to override it via CLI args or partial-config files. That's friction for what should be a per-environment decision.

The right shape is: modules are backend-agnostic, consumers wire the backend at the root module (in their environment-specific config).

## Recommended pattern for real use

In your real consuming environment, add a `backend.tf` at the root:

```hcl
# AWS — backend.tf
terraform {
  backend "s3" {
    bucket         = "your-tfstate-bucket"
    key            = "platform-dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
```

```hcl
# GCP — backend.tf
terraform {
  backend "gcs" {
    bucket = "your-tfstate-bucket"
    prefix = "platform-dev"
  }
}
```

Bootstrap the backend resources (the S3 bucket, DynamoDB table, GCS bucket) in a separate "bootstrap" Terraform stack that uses local state — solves the chicken-and-egg.

## Revisit when

- A team standardizes on Terragrunt — that handles backend config generation automatically, this whole question reframes.
- Terraform Cloud / TFE gets adopted org-wide — backend becomes `remote` and this ADR is moot.
