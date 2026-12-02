terraform {
  required_version = ">= 1.6"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 8.12"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.29"
    }
  }

  # State is kept locally by default. For a shared setup, create a GCS bucket
  # once and uncomment this block, then run `terraform init -migrate-state`.
  # backend "gcs" {
  #   bucket = "family-basket-tfstate"
  #   prefix = "staging"
  # }
}
