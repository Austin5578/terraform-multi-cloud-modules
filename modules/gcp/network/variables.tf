variable "name" {
  description = "Network name prefix (e.g. 'platform-dev')."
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

variable "region" {
  description = "GCP region (e.g. 'us-central1')."
  type        = string
}

variable "cidr" {
  description = "Primary CIDR for the network. Module subdivides for public/private + GKE secondary ranges."
  type        = string
  default     = "10.20.0.0/16"
}

variable "labels" {
  description = "Additional labels merged onto resources that support labels."
  type        = map(string)
  default     = {}
}
