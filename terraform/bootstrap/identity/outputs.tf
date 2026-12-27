output "workload_identity_provider" {
  value = google_iam_workload_identity_pool_provider.github.name
}

output "service_accounts" {
  value = {
    for key, account in google_service_account.github :
    key => account.email
  }
}

locals {
  infra_roles = toset([
    "roles/compute.networkAdmin",
    "roles/container.admin",
    "roles/artifactregistry.admin"
  ])
}

resource "google_project_iam_member" "infra" {
  for_each = local.infra_roles

  project = var.project_id
  role    = each.value

  member = "serviceAccount:${google_service_account.github["infra"].email}"
}

resource "google_storage_bucket_iam_member" "infra_state" {
  bucket = var.state_bucket

  role = "roles/storage.objectAdmin"

  member = "serviceAccount:${google_service_account.github["infra"].email}"

  condition {
    title = "SpendlyDevStateOnly"

    expression = "resource.name.startsWith('projects/_/buckets/${var.state_bucket}/objects/spendly/dev/')"
  }
}

resource "google_project_iam_member" "deploy" {
  project = var.project_id

  role = "roles/container.clusterViewer"

  member = "serviceAccount:${google_service_account.github["deploy"].email}"
}