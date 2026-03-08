terraform {
  required_version = ">= 1.6.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_container_cluster" "this" {
  name     = var.name
  location = var.location

  # Use existing VPC + private subnet
  network    = var.network_name
  subnetwork = var.private_subnet_name

  # We manage node pools separately, so remove the default
  remove_default_node_pool = true
  initial_node_count       = 1

  # Private cluster (control plane has a public endpoint by default; nodes are private)
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = var.pods_range_name
    services_secondary_range_name = var.services_range_name
  }

  # Workload Identity — GCP's IRSA equivalent
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  release_channel {
    channel = "REGULAR"
  }

  # Master authorized networks — restrict who can hit the public endpoint
  master_authorized_networks_config {
    dynamic "cidr_blocks" {
      for_each = var.master_authorized_cidrs
      content {
        cidr_block   = cidr_blocks.value.cidr
        display_name = cidr_blocks.value.name
      }
    }
  }

  resource_labels = merge(
    {
      environment = var.env
      managed_by  = "terraform"
    },
    var.labels
  )
}

resource "google_container_node_pool" "default" {
  name       = "${var.name}-default"
  cluster    = google_container_cluster.this.name
  location   = var.location
  node_count = var.node_count

  node_config {
    machine_type = var.machine_type
    disk_size_gb = 50
    disk_type    = "pd-standard"

    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
    ]

    labels = merge(
      { environment = var.env },
      var.labels
    )
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  upgrade_settings {
    max_surge       = 1
    max_unavailable = 0
  }
}
