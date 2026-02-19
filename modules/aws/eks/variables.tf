variable "name" {
  description = "Cluster name."
  type        = string
}

variable "env" {
  description = "Environment label (dev|staging|prod)."
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be one of: dev, staging, prod."
  }
}

variable "cluster_version" {
  description = "EKS cluster version (e.g. '1.29')."
  type        = string
  default     = "1.29"
}

variable "public_subnet_ids" {
  description = "Public subnet IDs (required for public endpoint + ELBs)."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnet IDs (node group placement)."
  type        = list(string)
}

variable "endpoint_public_access" {
  description = "Whether the API server endpoint is public-accessible. False for prod-grade isolation."
  type        = bool
  default     = true
}

variable "node_count" {
  description = "Desired node count in the managed node group."
  type        = number
  default     = 2
}

variable "instance_types" {
  description = "Instance types for the node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "tags" {
  description = "Additional tags merged onto all resources."
  type        = map(string)
  default     = {}
}
