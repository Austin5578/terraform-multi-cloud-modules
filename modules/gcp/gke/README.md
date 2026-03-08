# modules/gcp/gke

Regional GKE cluster + node pool + Workload Identity. Built to consume outputs from `modules/gcp/network`.

## Inputs

See `variables.tf`. Key inputs:

- `name`, `env` — naming + labeling
- `project_id` — required for Workload Identity pool
- `location` — region (e.g. `us-central1`) or zone (e.g. `us-central1-a`) for cheaper zonal cluster
- `network_name`, `private_subnet_name`, `pods_range_name`, `services_range_name` — wire from network module outputs
- `master_authorized_cidrs` — restrict who can hit the cluster API. Default is empty list (open). Set this for prod.

## Why regional cluster

Regional clusters spread control plane and nodes across zones in the region, surviving zonal outages. ~2x cost of a zonal cluster but the only sane choice for any tier above dev.

For a true cost-optimized dev: pass a single zone (e.g. `us-central1-a`) as `location` and node count = 1.

## Workload Identity

This module enables Workload Identity by default. To use it from a workload:

```yaml
# On a Kubernetes ServiceAccount
apiVersion: v1
kind: ServiceAccount
metadata:
  name: my-app
  annotations:
    iam.gke.io/gcp-service-account: my-app@PROJECT.iam.gserviceaccount.com
```

Then bind the GCP SA's role to allow the GKE SA to impersonate it. See [GCP docs](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity).
