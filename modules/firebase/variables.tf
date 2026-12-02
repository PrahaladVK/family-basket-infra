variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "name" {
  description = "Display name for this environment's web app."
  type        = string
}

variable "firestore_location" {
  description = "Firestore location."
  type        = string
}

variable "rules_source" {
  description = "Contents of the Firestore security rules file."
  type        = string
}
