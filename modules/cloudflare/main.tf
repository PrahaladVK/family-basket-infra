terraform {
  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
    }
  }
}

# Serverless SQLite database used by the notification Worker for push
# subscriptions and scheduled reminders (schema: worker/schema.sql in the app).
resource "cloudflare_d1_database" "this" {
  account_id = var.account_id
  name       = var.name
}
