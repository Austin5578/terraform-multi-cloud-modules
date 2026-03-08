output "cluster_name" {
  description = "GKE cluster name."
  value       = google_container_cluster.this.name
}

output "cluster_endpoint" {
  description = "GKE cluster master endpoint."
  value       = google_container_cluster.this.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Base64-encoded cluster CA cert."
  value       = google_container_cluster.this.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "workload_identity_pool" {
  description = "Workload Identity pool (for binding service accounts)."
  value       = google_container_cluster.this.workload_identity_config[0].workload_pool
}

output "node_pool_name" {
  description = "Default node pool name."
  value       = google_container_node_pool.default.name
}
