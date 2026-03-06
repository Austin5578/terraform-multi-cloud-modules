output "network_id" {
  description = "VPC network ID."
  value       = google_compute_network.this.id
}

output "network_name" {
  description = "VPC network name."
  value       = google_compute_network.this.name
}

output "public_subnet_name" {
  description = "Public subnet name."
  value       = google_compute_subnetwork.public.name
}

output "private_subnet_name" {
  description = "Private subnet name (where GKE nodes go)."
  value       = google_compute_subnetwork.private.name
}

output "private_subnet_self_link" {
  description = "Self link to the private subnet, for GKE consumption."
  value       = google_compute_subnetwork.private.self_link
}

output "pods_range_name" {
  description = "Secondary range name for GKE pods."
  value       = google_compute_subnetwork.private.secondary_ip_range[0].range_name
}

output "services_range_name" {
  description = "Secondary range name for GKE services."
  value       = google_compute_subnetwork.private.secondary_ip_range[1].range_name
}
