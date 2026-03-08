variable "name" {
  description = "Cluster name."
  type        = string
}

variable "env" {
  description = "Environment label."
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be one of: dev, staging, prod."
  }
}

variable "project_id" {
  description = "GCP project ID — required for Workload Identity pool."
  type        = string
}

variable "location" {
  description = "Region for regional cluster (e.g. 'us-central1'). Use a zone for cheaper zonal cluster."
  type        = string
}

variable "network_name" {
  description = "VPC network name (from network module output)."
  type        = string
}

variable "private_subnet_name" {
  description = "Private subnet name (from network module output)."
  type        = string
}

variable "pods_range_name" {
  description = "Secondary range name for pods (from network module output)."
  type        = string
}

variable "services_range_name" {
  description = "Secondary range name for services (from network module output)."
  type        = string
}

variable "node_count" {
  description = "Node count in the default node pool."
  type        = number
  default     = 2
}

variable "machine_type" {
  description = "GCE machine type for nodes."
  type        = string
  default     = "e2-medium"
}

variable "master_authorized_cidrs" {
  description = "List of CIDR blocks allowed to access the public master endpoint."
  type = list(object({
    cidr = string
    name = string
  }))
  default = []
}

variable "labels" {
  description = "Additional labels."
  type        = map(string)
  default     = {}
}
