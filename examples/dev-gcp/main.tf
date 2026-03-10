terraform {
  required_version = ">= 1.6.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

module "network" {
  source = "../../modules/gcp/network"

  name   = "${var.name}-net"
  env    = "dev"
  region = var.region
  cidr   = "10.20.0.0/16"
}

module "gke" {
  source = "../../modules/gcp/gke"

  name       = "${var.name}-gke"
  env        = "dev"
  project_id = var.project_id
  location   = var.region # regional cluster — set a zone instead for cheaper zonal

  network_name        = module.network.network_name
  private_subnet_name = module.network.private_subnet_name
  pods_range_name     = module.network.pods_range_name
  services_range_name = module.network.services_range_name

  node_count   = 2
  machine_type = "e2-medium"

  # In real use, restrict this to your office IP / VPN range
  master_authorized_cidrs = [
    {
      cidr = "0.0.0.0/0"
      name = "world-dev-only"
    }
  ]
}
