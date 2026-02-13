variable "name" {
  description = "Name prefix applied to all resources (e.g. 'platform-dev')."
  type        = string
  validation {
    condition     = length(var.name) >= 2 && length(var.name) <= 30
    error_message = "name must be 2-30 characters."
  }
}

variable "env" {
  description = "Environment label (dev|staging|prod). Used for tagging + cost allocation."
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be one of: dev, staging, prod."
  }
}

variable "cidr" {
  description = "VPC CIDR block. Module subdivides this into public + private subnets."
  type        = string
  default     = "10.0.0.0/16"
  validation {
    condition     = can(cidrnetmask(var.cidr))
    error_message = "cidr must be a valid CIDR block."
  }
}

variable "azs" {
  description = "Availability zones to span. 2-3 recommended."
  type        = list(string)
  validation {
    condition     = length(var.azs) >= 2 && length(var.azs) <= 3
    error_message = "azs must be 2 or 3 availability zones."
  }
}

variable "single_nat_gateway" {
  description = "If true, use a single NAT gateway (cheap, dev/staging). If false, one NAT per AZ (prod-grade HA)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags merged onto all resources."
  type        = map(string)
  default     = {}
}
