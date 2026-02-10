# terraform-multi-cloud-modules

> Reusable Terraform modules for AWS and GCP that share a consistent input contract. Same variables, same outputs, same module shape — pick your cloud at the example layer.

[![Terraform Validate](https://github.com/Austin5578/terraform-multi-cloud-modules/actions/workflows/terraform-validate.yml/badge.svg)](https://github.com/Austin5578/terraform-multi-cloud-modules/actions/workflows/terraform-validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## What this is

A small library of Terraform modules that I use as a starting point when standing up infrastructure on AWS or GCP. The point isn't to wrap every cloud feature — it's to keep the **module input contract consistent across clouds** so an environment definition can swap underneath without rewriting the consumer's `main.tf`.

If you've ever had to "port" a Terraform stack from one cloud to another mid-project, this is the shape that would have saved you a week.

## What's in it

| Module | Cloud | What it does |
|---|---|---|
| `modules/aws/vpc` | AWS | VPC + public/private subnets across 2–3 AZs, NAT gateway, route tables, tags |
| `modules/aws/eks` | AWS | EKS cluster + managed node group + IRSA OIDC provider |
| `modules/gcp/network` | GCP | VPC + regional public/private subnets, Cloud NAT, firewall basics |
| `modules/gcp/gke` | GCP | Regional GKE cluster + node pool + workload identity |

## Shape

```mermaid
flowchart LR
    A[examples/dev-aws] -->|uses| B[modules/aws/vpc]
    A -->|uses| C[modules/aws/eks]
    D[examples/dev-gcp] -->|uses| E[modules/gcp/network]
    D -->|uses| F[modules/gcp/gke]
    B & E -.-> G[(consistent inputs:<br/>name, env, cidr, azs)]
    C & F -.-> H[(consistent inputs:<br/>name, env, version, node_count)]
```

The input contract (`name`, `env`, `cidr`, `azs/regions`, `node_count`, `cluster_version`) is the abstraction layer. Cloud-specific stuff (instance types, machine families, regional differences) lives inside the module — callers don't see it.

## Quick start

### AWS
```bash
cd examples/dev-aws
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
terraform init
terraform plan
terraform apply
```

### GCP
```bash
cd examples/dev-gcp
cp terraform.tfvars.example terraform.tfvars
gcloud auth application-default login
terraform init
terraform plan
terraform apply
```

## Requirements

- Terraform `>= 1.6.0`
- AWS provider `>= 5.0` / Google provider `>= 5.0`
- Authenticated session for the target cloud

## Decisions worth knowing

See `docs/` for ADRs:
- [ADR-001 — Multi-cloud abstraction strategy](docs/ADR-001-multi-cloud-abstraction-strategy.md) — why we picked "consistent inputs" over "single module that branches on `var.cloud`"
- [ADR-002 — State backend choice](docs/ADR-002-state-backend-choice.md) — local state for examples, with notes on how to swap in S3/GCS for real use

## Limitations & honest caveats

- This is a **starter library**, not a Terraform-AWS-Modules replacement. Use for green-field projects, audit before prod.
- AWS examples assume the caller has IAM `AdministratorAccess` or equivalent — narrow this before real use.
- GKE module uses regional cluster (more expensive but more resilient than zonal). If cost matters more than HA, change `location` in the module.
- No DNS, no certs, no DB — those are separate concerns. Add `aws/route53`, `gcp/dns`, `aws/rds`, `gcp/cloudsql` modules if needed.

## License

MIT — see [LICENSE](LICENSE).
