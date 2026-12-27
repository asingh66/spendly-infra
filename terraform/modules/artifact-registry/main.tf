resource "google_artifact_registry_repository" "docker" {
  project       = var.project_id
  location      = var.region
  repository_id = var.repository_id

  description = "Spendly Docker image repository"

  format = "DOCKER"

  labels = {
    application = "spendly"
    environment = var.environment
    managed_by  = "terraform"
  }
}