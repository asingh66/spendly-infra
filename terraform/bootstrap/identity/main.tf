locals {
  repositories = {
    ci     = "spendly"
    infra  = "spendly-infra"
    deploy = "spendly-deployment"
  }
}

resource "google_service_account" "github" {
  for_each = local.repositories

  account_id   = "spendly-${each.key}-sa"
  display_name = "GitHub Actions - ${each.value}"
}

resource "google_iam_workload_identity_pool" "github" {
  project                   = var.project_id
  workload_identity_pool_id = "spendly-github-pool"

  display_name = "Spendly GitHub Actions Pool"
  description  = "External identities from GitHub Actions"
}


resource "google_iam_workload_identity_pool_provider" "github" {
  project = var.project_id

  workload_identity_pool_id = (
    google_iam_workload_identity_pool.github
    .workload_identity_pool_id
  )

  workload_identity_pool_provider_id = "github-provider"

  display_name = "GitHub OIDC Provider"

  attribute_mapping = {
    "google.subject"                = "assertion.sub"
    "attribute.repository"          = "assertion.repository"
    "attribute.repository_id"       = "assertion.repository_id"
    "attribute.repository_owner_id" = "assertion.repository_owner_id"
    "attribute.ref"                 = "assertion.ref"
  }

  attribute_condition = join(" && ", [
    "assertion.repository_owner_id == '${var.github_owner_id}'",
    "assertion.repository_id in ${jsonencode(values(var.repository_ids))}",
    "assertion.ref == 'refs/heads/main'"
  ])

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}


resource "google_service_account_iam_member" "github_wif" {
  for_each = local.repositories

  service_account_id = google_service_account.github[each.key].name

  role = "roles/iam.workloadIdentityUser"

  member = join("/", [
    "principalSet://iam.googleapis.com",
    google_iam_workload_identity_pool.github.name,
    "attribute.repository_id",
    var.repository_ids[each.key]
  ])
}

resource "google_artifact_registry_repository_iam_member" "ci_writer" {
  project    = var.project_id
  location   = var.region
  repository = var.artifact_registry_name

  role = "roles/artifactregistry.writer"

  member = "serviceAccount:${google_service_account.github["ci"].email}"
}

resource "google_project_iam_custom_role" "terraform_state_lister" {
  project     = var.project_id
  role_id     = "terraformStateLister"
  title       = "Terraform State Lister"
  description = "Allows Terraform workspace discovery"

  permissions = [
    "storage.objects.list"
  ]
}

resource "google_storage_bucket_iam_member" "infra_state_lister" {
  bucket = var.state_bucket

  role = google_project_iam_custom_role.terraform_state_lister.name

  member = "serviceAccount:${google_service_account.github["infra"].email}"
}