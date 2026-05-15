locals {
  # Each service -> list of topic keys (not subscription names) where it
  # should be granted Azure Service Bus Data Receiver at topic scope.
  # Topic-scope grants permit receive from any subscription under that topic,
  # which is a clean mapping of "this service consumes events from this topic".
  service_to_receive_topics = {
    login               = ["login"]
    op-registration     = ["op_registration"]
    op-consultation     = ["op_consultation"]
    billing-management  = ["billing_management"]
    file-management     = ["file_management"]
    health-repo-service = ["health_repo_service"]
    abdm-m2             = ["abha_m2"]
    abdm-m3             = ["abha_m3"]

    # notification-service receives from every topic where its subscription
    # is attached (see servicebus/locals.tf topics_subscriptions).
    notification-service = [
      "login",
      "user_management",
      "hospital_management",
      "op_registration",
      "billing_management",
      "abha_m2",
    ]

    # audit-service is a subscriber on every topic in the platform.
    audit-service = [
      "login",
      "user_management",
      "hospital_management",
      "op_registration",
      "op_consultation",
      "billing_management",
      "file_management",
      "health_repo_service",
      "abha_m2",
      "abha_m3",
    ]
  }

  # Flatten (service, topic) pairs into a single map keyed by "<service>.<topic>"
  # so azurerm_role_assignment can for_each over it.
  receiver_assignments = merge([
    for service, topics in local.service_to_receive_topics : {
      for topic in topics :
      "${service}.${topic}" => {
        service_key = service
        topic_key   = topic
      }
    }
  ]...)
}
