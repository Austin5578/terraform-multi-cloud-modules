# modules/aws/eks

EKS cluster + managed node group + OIDC provider for IRSA. Built to consume the output of `modules/aws/vpc`.

## Inputs

See `variables.tf`. Key inputs:

- `name`, `env` — naming + tagging
- `cluster_version` — EKS Kubernetes version (default `1.29`)
- `public_subnet_ids`, `private_subnet_ids` — wire from VPC module outputs
- `endpoint_public_access` — `true` for dev convenience, `false` for prod
- `node_count`, `instance_types` — node group sizing

## Outputs

`cluster_name`, `cluster_endpoint`, `cluster_ca_data`, `oidc_provider_arn`, `oidc_issuer_url`, `node_group_arn`.

## Why IRSA is set up by default

IRSA (IAM Roles for Service Accounts) is the standard way to give workloads in EKS access to AWS APIs without instance-level credentials. Setting up the OIDC provider once at cluster creation means downstream consumers can attach roles to ServiceAccounts without re-bootstrapping the cluster.

## Cost note

Managed node group with `t3.medium × 2` = ~$60/month for dev. Cluster control plane itself is ~$73/month flat. Stop the cluster when not using.
