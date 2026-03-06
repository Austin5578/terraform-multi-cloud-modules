# modules/gcp/network

A GCP VPC with public + private regional subnets, Cloud NAT, and firewall basics. Built to be consumed by `modules/gcp/gke`.

## Inputs

| Name | Required | Default |
|---|---|---|
| `name` | yes | — |
| `env` | yes | — |
| `region` | yes | — |
| `cidr` | no | `10.20.0.0/16` |
| `labels` | no | `{}` |

## Outputs

`network_id`, `network_name`, `public_subnet_name`, `private_subnet_name`, `private_subnet_self_link`, `pods_range_name`, `services_range_name`.

## Notes

- Secondary IP ranges for GKE pods + services are provisioned in the private subnet. The `gke` module consumes these by range name.
- Firewall opens IAP-only SSH (no public 0.0.0.0/0 SSH). Use `gcloud compute ssh INSTANCE --tunnel-through-iap`.
- Cloud NAT is set to `AUTO_ONLY` IP allocation — fine for dev, consider static IPs for outbound allowlisting in prod.
- VPC flow logs enabled at 5-second intervals with 50% sampling. Adjust per cost/visibility needs.
