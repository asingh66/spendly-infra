terraform {
  backend "gcs" {
    prefix = "spendly/dev"
  }
}