
resource "google_container_cluster" "autopilot" {
  project  = var.project_id
  name     = var.cluster_name
  location = var.region

  enable_autopilot = true

  network    = var.network_self_link
  subnetwork = var.subnet_self_link

  networking_mode = "VPC_NATIVE"

  ip_allocation_policy {
    cluster_secondary_range_name  = var.pod_range_name
    services_secondary_range_name = var.service_range_name
  }

  release_channel {
    channel = "REGULAR"
  }

  deletion_protection = true

  resource_labels = {
    application = "spendly"
    environment = var.environment
    managed_by  = "terraform"
  }
}
