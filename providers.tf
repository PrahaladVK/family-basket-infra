# Credentials come from the environment, never from this repository:
#   Google:     gcloud auth application-default login
#   Cloudflare: export CLOUDFLARE_API_TOKEN=...
provider "google" {
  project               = var.project_id
  region                = var.region
  user_project_override = true
  billing_project       = var.project_id
}

provider "google-beta" {
  project               = var.project_id
  region                = var.region
  user_project_override = true
  billing_project       = var.project_id
}

provider "cloudflare" {}
