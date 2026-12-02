terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
    }
    google-beta = {
      source = "hashicorp/google-beta"
    }
  }
}

locals {
  services = toset([
    "serviceusage.googleapis.com",
    "firebase.googleapis.com",
    "firestore.googleapis.com",
    "firebaserules.googleapis.com",
    "firebasehosting.googleapis.com",
    "identitytoolkit.googleapis.com",
  ])

  hosting_site_id = "${var.project_id}-app"
}

# 1. Turn on the Google APIs the app needs. They are left on when this is
#    destroyed, so other things in the project don't break.
resource "google_project_service" "this" {
  for_each = local.services

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# 2. Add Firebase to the Google Cloud project.
resource "google_firebase_project" "this" {
  provider = google-beta
  project  = var.project_id

  depends_on = [google_project_service.this]
}

# 3. The Firestore database the app reads and writes.
resource "google_firestore_database" "this" {
  project     = var.project_id
  name        = "(default)"
  location_id = var.firestore_location
  type        = "FIRESTORE_NATIVE"

  # Protect family data: Terraform refuses to delete this database.
  delete_protection_state = "DELETE_PROTECTION_ENABLED"
  deletion_policy         = "ABANDON"

  depends_on = [google_firebase_project.this]
}

# 4. Security rules: who can read and write what. A new ruleset is created
#    whenever the rules file changes, then the release points Firestore at it.
resource "google_firebaserules_ruleset" "firestore" {
  project = var.project_id

  source {
    files {
      name    = "firestore.rules"
      content = var.rules_source
    }
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [google_firestore_database.this]
}

resource "google_firebaserules_release" "firestore" {
  project      = var.project_id
  name         = "cloud.firestore"
  ruleset_name = "projects/${var.project_id}/rulesets/${google_firebaserules_ruleset.firestore.name}"

  lifecycle {
    replace_triggered_by = [google_firebaserules_ruleset.firestore]
  }
}

# 5. The web app registration (gives the app its Firebase config).
resource "google_firebase_web_app" "this" {
  provider        = google-beta
  project         = var.project_id
  display_name    = var.name
  deletion_policy = "DELETE"

  depends_on = [google_firebase_project.this]
}

# 6. A Hosting site for this environment, linked to the web app.
resource "google_firebase_hosting_site" "this" {
  provider = google-beta
  project  = var.project_id
  site_id  = local.hosting_site_id
  app_id   = google_firebase_web_app.this.app_id
}
