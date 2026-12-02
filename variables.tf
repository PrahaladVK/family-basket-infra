variable "project_id" {
  description = "ID of an existing Google Cloud project to set Family Basket up in."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be 6-30 characters: lowercase letters, digits and hyphens."
  }
}

variable "environment" {
  description = "Name of this copy of the app, used in resource names (for example staging or prod)."
  type        = string
  default     = "staging"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "region" {
  description = "Default Google Cloud region."
  type        = string
  default     = "asia-south1"
}

variable "firestore_location" {
  description = "Where Firestore stores data. Cannot be changed after the database is created."
  type        = string
  default     = "asia-south1"
}

variable "firestore_rules_file" {
  description = "Path to the Firestore security rules to deploy."
  type        = string
  default     = "rules/firestore.rules"
}

variable "cloudflare_account_id" {
  description = "Cloudflare account that hosts the notification Worker's D1 database."
  type        = string
}
