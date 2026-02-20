variable "name" {
  description = "Name prefix for resources (e.g. 'platform')."
  type        = string
  default     = "platform"
}

variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}
