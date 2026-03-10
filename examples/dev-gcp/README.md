# examples/dev-gcp

End-to-end dev environment on GCP: VPC + GKE, both from this repo's modules.

## Usage

```bash
gcloud auth application-default login
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars with your project_id
terraform init
terraform plan
terraform apply
```

## What this provisions

- VPC with public/private subnets in `us-central1`, Cloud NAT, IAP SSH firewall
- Regional GKE 1.29 cluster with Workload Identity enabled
- 2× e2-medium node pool

## Estimated cost

~$200/month if left running 24/7:
- Regional GKE management fee: ~$72/mo
- 2× e2-medium: ~$50/mo
- Cloud NAT: ~$45/mo
- Plus egress / logs

Destroy when done: `terraform destroy`.

## Connecting kubectl

```bash
gcloud container clusters get-credentials platform-gke --region us-central1
kubectl get nodes
```
