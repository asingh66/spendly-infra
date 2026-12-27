
data "google_compute_network" "existing" {
  name    = var.vpc_name
  project = var.project_id
}

resource "google_compute_subnetwork" "gke" {
  name          = var.subnet_name
  project       = var.project_id
  region        = var.region
  network       = data.google_compute_network.existing.self_link
  ip_cidr_range = var.node_cidr

  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "spendly-pods"
    ip_cidr_range = var.pod_cidr
  }

  secondary_ip_range {
    range_name    = "spendly-services"
    ip_cidr_range = var.service_cidr
  }
}
