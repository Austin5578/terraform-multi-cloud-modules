# modules/aws/vpc

A VPC with public/private subnets across 2-3 AZs, NAT gateway(s), and route tables wired correctly for EKS.

## Inputs

| Name | Type | Default | Required |
|---|---|---|---|
| `name` | string | — | yes |
| `env` | string | — | yes (one of: dev, staging, prod) |
| `cidr` | string | `10.0.0.0/16` | no |
| `azs` | list(string) | — | yes (2-3 AZs) |
| `single_nat_gateway` | bool | `true` | no |
| `tags` | map(string) | `{}` | no |

## Outputs

`vpc_id`, `vpc_cidr`, `public_subnet_ids`, `private_subnet_ids`, `internet_gateway_id`, `nat_gateway_ids`.

## Usage

```hcl
module "vpc" {
  source = "../../modules/aws/vpc"

  name = "platform"
  env  = "dev"
  cidr = "10.10.0.0/16"
  azs  = ["us-east-1a", "us-east-1b", "us-east-1c"]

  single_nat_gateway = true # dev — use false for prod
}
```

## What it does NOT include

- VPN gateway, Transit Gateway, peering — add at the consumer layer when needed
- VPC flow logs — recommend enabling at the org level via SCPs, not per-VPC
- DHCP options — leaves AWS defaults
