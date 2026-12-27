terraform {
  backend "gcs" {
    prefix = "spendly/bootstrap/identity"
  }
}