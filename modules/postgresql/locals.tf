locals {
  common_tags = merge(var.tags, {
    managed_by = "terraform"
    module     = "postgresql"
  })

  # Per-microservice databases. Same topology across environments.
  databases = toset([
    "user_management",
    "hospital_management",
    "op_registration",
    "op_consultation",
    "billing_management",
    "file_management",
    "queue_management",
    "notification",
    "audit_schema",
    "health_repo",
    "abha_m2",
    "abha_m3",
    "terminology_service",
    "patient_service",
    "investigation",
  ])
}
