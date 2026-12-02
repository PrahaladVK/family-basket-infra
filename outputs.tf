output "hosting_url" {
  description = "Where this copy of the app is served."
  value       = module.firebase.hosting_url
}

output "web_app_id" {
  description = "Firebase web app ID."
  value       = module.firebase.web_app_id
}

output "firestore_database" {
  description = "Firestore database name."
  value       = module.firebase.firestore_database
}

output "d1_database_id" {
  description = "Put this in the Worker's wrangler.toml as database_id."
  value       = module.cloudflare.d1_database_id
}

output "worker_allowed_origins" {
  description = "Value for the Worker's ALLOWED_ORIGINS setting (its CORS allowlist)."
  value       = module.firebase.allowed_origins
}
