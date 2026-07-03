locals {
  common_tags = merge(var.tags, {
    managed_by = "terraform"
    module     = "servicebus"
  })
  topics_subscriptions = {
    abha_m2 = [
      "health_repo_service",
      "notification_service",
      "op_consultation",
      "op_registration",
      "queue_management",
    ]
    abha_m3 = []
    audit_service = [
      "facility_management",
    ]
    billing_management = [
      "audit-service",
      "notification_service",
      "op_registration",
    ]
    billing_management_inbound = [
      "billing_management",
    ]
    facility_management = [
      "audit_service",
      "billing_management",
      "notification_service",
      "op_consultation",
      "op_registration",
      "queue_management",
      "user_management",
      "patient_service",
    ]
    file_management = [
      "audit-service",
    ]
    health_repo_service = [
      "abha_m2",
      "audit_service",
    ]
    hospital_management = [
      "audit-service",
      "billing_management",
      "notification_service",
      "op_consultation",
      "op_registration",
      "queue_management",
      "user_management",
    ]
    login = [
      "notification_service",
    ]
    op_consultation = [
      "abha_m2",
      "audit-service",
      "health_repo_service",
      "op_registration",
    ]
    op_registration = [
      "abha_m2",
      "audit-service",
      "billing_management",
      "facility_management",
      "file_management",
      "hospital_management",
      "notification_service",
      "op_consultation",
      "op_registration",
      "queue_management",
      "user_management",
      "patient_service",
    ]
    patient_service = [
      "file_management",
      "notification_service",
    ]
    queue_management = [
      "abha_m2",
      "facility_management",
      "op_registration",
    ]
    user_management = [
      "audit-service",
      "login",
      "op_consultation",
      "op_registration",
    ]
  }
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
