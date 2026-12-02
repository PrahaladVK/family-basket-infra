output "hosting_url" {
  value = google_firebase_hosting_site.this.default_url
}

output "web_app_id" {
  value = google_firebase_web_app.this.app_id
}

output "firestore_database" {
  value = google_firestore_database.this.name
}

output "allowed_origins" {
  value = join(",", [
    "https://${local.hosting_site_id}.web.app",
    "https://${local.hosting_site_id}.firebaseapp.com",
  ])
}
