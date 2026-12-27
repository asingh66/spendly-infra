variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "repository_id" {
  type        = string
  description = "The ID of the Artifact Registry repository"
}

variable "environment" {
  type = string
}