variable "project_id" {
  type        = string
  description = "GCP Project ID"
}

variable "region" {
  type        = string
  description = "GCP region"
  default     = "us-east4"
}

variable "environment" {
  type        = string
  description = "Environment name"
  default     = "dev"
}

variable "repository_id" {
  type        = string
  description = "Artifact Registry repository ID"
}
