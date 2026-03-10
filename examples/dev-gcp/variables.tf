variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "name" {
  description = "Name prefix."
  type        = string
  default     = "platform"
}

variable "region" {
  description = "GCP region for regional cluster."
  type        = string
  default     = "us-central1"
}
