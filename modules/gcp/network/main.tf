terraform {
  required_version = ">= 1.6.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

locals {
  common_labels = merge(
    {
      environment = var.env
      managed_by  = "terraform"
      module      = "terraform-multi-cloud-modules-gcp-network"
    },
    var.labels
  )
}

resource "google_compute_network" "this" {
  name                    = var.name
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

resource "google_compute_subnetwork" "public" {
  name          = "${var.name}-public"
  ip_cidr_range = cidrsubnet(var.cidr, 4, 0)
  region        = var.region
  network       = google_compute_network.this.id

  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_subnetwork" "private" {
  name          = "${var.name}-private"
  ip_cidr_range = cidrsubnet(var.cidr, 4, 1)
  region        = var.region
  network       = google_compute_network.this.id

  private_ip_google_access = true

  # Secondary ranges for GKE pods + services
  secondary_ip_range {
    range_name    = "${var.name}-pods"
    ip_cidr_range = cidrsubnet(var.cidr, 4, 4)
  }
  secondary_ip_range {
    range_name    = "${var.name}-services"
    ip_cidr_range = cidrsubnet(var.cidr, 8, 80)
  }

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_router" "nat" {
  name    = "${var.name}-router"
  region  = var.region
  network = google_compute_network.this.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "${var.name}-nat"
  router                             = google_compute_router.nat.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

resource "google_compute_firewall" "allow_internal" {
  name      = "${var.name}-allow-internal"
  network   = google_compute_network.this.name
  direction = "INGRESS"

  source_ranges = [var.cidr]

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "icmp"
  }
}

resource "google_compute_firewall" "allow_iap_ssh" {
  name      = "${var.name}-allow-iap-ssh"
  network   = google_compute_network.this.name
  direction = "INGRESS"

  # GCP IAP source range — see https://cloud.google.com/iap/docs/using-tcp-forwarding
  source_ranges = ["35.235.240.0/20"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}
