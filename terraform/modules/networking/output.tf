output "network_self_link" {
  value = data.google_compute_network.existing.self_link
}

output "subnet_self_link" {
  value = google_compute_subnetwork.gke.self_link
}

output "pod_range_name" {
  value = google_compute_subnetwork.gke.secondary_ip_range[0].range_name
}

output "service_range_name" {
  value = google_compute_subnetwork.gke.secondary_ip_range[1].range_name
}