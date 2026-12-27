terraform {
  backend "gcs" {
    bucket = "ai-lab-509305-spendly-tfstate"
    prefix = "terraform/state"
  }
}
