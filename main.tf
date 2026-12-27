# Main infrastructure configuration for Spendly
# This file orchestrates modules for the specified environment

locals {
  resource_prefix = "${var.app_name}-${var.environment}"
}

# Example: Create a GCS bucket for the application
resource "google_storage_bucket" "app_bucket" {
  name          = "${local.resource_prefix}-bucket-${data.google_client_config.current.project}"
  location      = var.region
  force_destroy = var.environment != "prod" ? true : false

  uniform_bucket_level_access = true

  labels = {
    environment = var.environment
    app         = var.app_name
  }
}

# Data source for current GCP config
data "google_client_config" "current" {}
