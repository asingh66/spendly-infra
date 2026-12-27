variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "us-east4"
}

variable "github_owner" {
  type = string
}

variable "github_owner_id" {
  type = string
}

variable "repository_ids" {
  type = map(string)
}

variable "state_bucket" {
  type = string
}

variable "artifact_registry_name" {
  type    = string
  default = "spendly"
}