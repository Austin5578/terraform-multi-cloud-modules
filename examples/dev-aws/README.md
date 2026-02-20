# examples/dev-aws

End-to-end dev environment on AWS: VPC + EKS, both from this repo's modules.

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars
terraform init
terraform plan
terraform apply
```

## What this provisions

- VPC across 2 AZs (`us-east-1a`, `us-east-1b` by default) with public + private subnets, single NAT
- EKS 1.29 cluster with 2× t3.medium managed node group
- IRSA-ready OIDC provider

## Estimated cost

~$140/month if left running 24/7:
- EKS control plane: ~$73/mo flat
- 2× t3.medium: ~$60/mo
- NAT gateway + EIP: ~$33/mo (single NAT)
- Logs / data transfer: small but not zero

Destroy when done: `terraform destroy`.

## Connecting kubectl

```bash
aws eks --region us-east-1 update-kubeconfig --name platform-eks
kubectl get nodes
```
