locals {
  name = "family-basket-${var.environment}"
}

# Google Cloud side: APIs, Firebase, Firestore with its security rules, Hosting.
module "firebase" {
  source = "./modules/firebase"

  providers = {
    google      = google
    google-beta = google-beta
  }

  project_id         = var.project_id
  name               = local.name
  firestore_location = var.firestore_location
  rules_source       = file("${path.root}/${var.firestore_rules_file}")
}

# Cloudflare side: the D1 database the notification Worker stores push
# subscriptions and reminders in. The Worker code itself is deployed with
# wrangler from the app repository, using the database ID output below.
module "cloudflare" {
  source = "./modules/cloudflare"

  account_id = var.cloudflare_account_id
  name       = local.name
}
