project_id             = "ai-lab-509305"
region                 = "us-east4"
environment            = "dev"
repository_id = "spendly"

vpc_name     = "day1-vpc"
subnet_name  = "spendly-dev-subnet"
cluster_name = "spendly-dev-cluster"

node_cidr    = "10.10.0.0/24"
pod_cidr     = "10.20.0.0/16"
service_cidr = "10.30.0.0/20"