output "artifact_registry_url" {
  description = "Docker image repository URL"

  value = module.artifact_registry.repository_url
}