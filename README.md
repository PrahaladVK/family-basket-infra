# family-basket-infra

Terraform that builds the cloud setup for [Family Basket](https://github.com/PrahaladVK/family-basket), my shared family grocery list app, on **Google Cloud (Firebase)** and **Cloudflare**.

I first set the app up by hand through the Firebase and Cloudflare consoles. This repository describes the same setup as code, so a fresh copy (for example a staging environment) can be created, reviewed and torn down with a few commands instead of a page of manual steps.

[![Terraform checks](https://github.com/PrahaladVK/family-basket-infra/actions/workflows/terraform.yml/badge.svg)](https://github.com/PrahaladVK/family-basket-infra/actions/workflows/terraform.yml)

## What it creates

```
Google Cloud project (existing)
├── APIs: Firebase, Firestore, Security Rules, Hosting, Identity Toolkit
├── Firebase project
├── Firestore database (native mode, delete protection on)
│   └── Security rules  ← rules/firestore.rules, released as "cloud.firestore"
├── Firebase web app
└── Hosting site  <project>-app.web.app

Cloudflare account
└── D1 database  (push subscriptions and reminders for the notification Worker)
```

| Path | What |
|---|---|
| `main.tf` | Wires the two modules together |
| `modules/firebase/` | APIs, Firebase project, Firestore, security rules, web app, Hosting site |
| `modules/cloudflare/` | D1 database |
| `rules/firestore.rules` | The app's Firestore security rules (copied from the app repository) |
| `environments/*.tfvars.example` | Settings for each environment; copy and fill in |
| `.github/workflows/terraform.yml` | Runs `terraform fmt` and `terraform validate` on every push |

## Design decisions

- **Modules per cloud.** Google and Cloudflare resources live in separate modules with their own inputs and outputs, so each side can be changed or reused on its own.
- **Data is protected.** The Firestore database has delete protection and `deletion_policy = "ABANDON"`, so `terraform destroy` can never wipe family data.
- **Security rules are versioned.** Changing `rules/firestore.rules` creates a new ruleset and moves the release to it (`create_before_destroy` + `replace_triggered_by`), so there is no moment with no rules in place.
- **APIs stay on.** `disable_on_destroy = false` stops a destroy from switching off APIs other things in the project may use.
- **No secrets in the repository.** Credentials come from the environment, real `.tfvars` files and state are git-ignored, and only `.example` files are committed.
- **Inputs are validated.** `project_id` and `environment` are checked before anything is sent to Google.
- **Outputs feed the app.** `d1_database_id` and `worker_allowed_origins` are exactly the values the Worker's `wrangler.toml` needs.
- **Pinned providers.** `~> 8.12` (Google) and `~> 5.29` (Cloudflare), with a lock file, so a new provider release can't change behaviour unexpectedly.

## Usage

Requirements: Terraform 1.6+, an existing Google Cloud project, and a Cloudflare account.

```bash
# Credentials (never stored in this repository)
gcloud auth application-default login
export CLOUDFLARE_API_TOKEN=...        # token with D1 edit permission

# Settings
cp environments/staging.tfvars.example environments/staging.tfvars
# edit project_id and cloudflare_account_id

terraform init
terraform plan  -var-file=environments/staging.tfvars
terraform apply -var-file=environments/staging.tfvars
```

After `apply`, put the `d1_database_id` and `worker_allowed_origins` outputs into the Worker's `wrangler.toml`, then deploy the app and Worker from the [app repository](https://github.com/PrahaladVK/family-basket).

### Remote state

State is local by default. For a team setup, create a Cloud Storage bucket once, uncomment the `backend "gcs"` block in `versions.tf`, and run `terraform init -migrate-state`.

## Not managed here (yet)

- **Sign-in providers.** Turning on email and Google sign-in through Terraform needs Identity Platform, which requires the paid Blaze plan; the app runs on the free plan, so this is done once in the Firebase console.
- **Worker code.** The Worker script is deployed with `wrangler` from the app repository, because it is built and versioned with the app.
