locals {
  common_tags = merge(var.tags, {
    managed_by = "terraform"
    module     = "servicebus"
  })

  # Topic -> list of subscription names. Mirrors the microservice pub/sub
  # topology; same across environments.
  topics_subscriptions = {
    login = [
      "notification-service",
      "audit-service",
    ]

    user_management = [
      "login",
      "op-registration",
      "op-consultation",
      "notification-service",
      "audit-service",
    ]

    hospital_management = [
      "op-registration",
      "op-consultation",
      "billing-management",
      "notification-service",
      "abdm-m2",
      "audit-service",
    ]

    op_registration = [
      "op-consultation",
      "billing-management",
      "file-management",
      "health-repo-service",
      "abdm-m2",
      "notification-service",
      "audit-service",
    ]

    op_consultation = [
      "health-repo-service",
      "abdm-m2",
      "audit-service",
    ]

    billing_management = [
      "notification-service",
      "audit-service",
    ]

    file_management = [
      "audit-service",
    ]

    health_repo_service = [
      "abdm-m2",
      "audit-service",
    ]

    abha_m2 = [
      "op-registration",
      "health-repo-service",
      "notification-service",
      "audit-service",
    ]

    abha_m3 = [
      "audit-service",
    ]
  }

  # Flatten topic x subscription into a single map keyed by "<topic>.<sub>"
  # so azurerm_servicebus_subscription can for_each over it.
  subscriptions_flat = merge([
    for topic_name, subs in local.topics_subscriptions : {
      for sub in subs :
      "${topic_name}.${sub}" => {
        topic_key         = topic_name
        subscription_name = sub
      }
    }
  ]...)
}
