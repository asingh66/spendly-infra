module "artifact_registry" {
  source = "../../modules/artifact-registry"

  project_id    = var.project_id
  region        = var.region
  repository_id = var.repository_id
  environment   = var.environment
}


module "networking" {
  source = "../../modules/networking"

  project_id   = var.project_id
  region       = var.region
  vpc_name     = var.vpc_name
  subnet_name  = var.subnet_name
  node_cidr    = var.node_cidr
  pod_cidr     = var.pod_cidr
  service_cidr = var.service_cidr
}

module "gke" {
  source = "../../modules/gke"

  project_id   = var.project_id
  region       = var.region
  cluster_name = var.cluster_name
  environment  = var.environment

  network_self_link  = module.networking.network_self_link
  subnet_self_link   = module.networking.subnet_self_link
  pod_range_name     = module.networking.pod_range_name
  service_range_name = module.networking.service_range_name
}
