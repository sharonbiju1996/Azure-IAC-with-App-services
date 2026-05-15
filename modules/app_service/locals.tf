locals {
  common_tags = merge(var.tags, {
    managed_by = "terraform"
    module     = "app_service"
  })

  java_services = [
    "login",
    "user-management",
    "hospital-management",
    "op-registration",
    "op-consultation",
    "billing-management",
    "file-management",
    "queue-management",
    "notification-service",
    "audit-service",
    "health-repo-service",
    "abdm-m1",
    "abdm-m2",
    "abdm-m3",
    "terminology-proxy",
  ]

  python_services = [
    "python-ai",
  ]

  # service_key -> { runtime, health_check_path }
  # Java Spring Boot services expose Actuator at /actuator/health.
  # python-ai exposes a plain /health endpoint instead.
  services = merge(
    { for s in local.java_services : s => {
      runtime           = "java"
      health_check_path = "/actuator/health"
    } },
    { for s in local.python_services : s => {
      runtime           = "python"
      health_check_path = "/health"
    } },
  )

  # SPRING_PROFILES_ACTIVE is Spring-specific, so it's only applied to Java
  # services. The other settings are runtime-agnostic.
  java_app_settings = {
    SPRING_PROFILES_ACTIVE                = var.environment
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    WEBSITE_DNS_SERVER                    = "168.63.129.16"
  }

  python_app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    WEBSITE_DNS_SERVER                    = "168.63.129.16"
  }

  # Per-service overrides layered on top of the runtime defaults. Login is the
  # SSO/auth entrypoint, so it needs its server port pinned and Key Vault
  # secret integration on, plus an SSO-team IP allowlist sourced from tfvars.
  # Priority 100 collides with allow-apim's 100 by design; Azure permits it
  # and the rule order is deterministic by name when priorities tie.
  service_overrides = {
    login = {
      app_settings = {
        SERVER_PORT                                = "80"
        SPRING_CLOUD_AZURE_KEYVAULT_SECRET_ENABLED = "true"
      }
      app_command_line = "java -jar /home/site/wwwroot/*.jar --server.port=80"
      extra_ip_allows  = var.login_extra_ip_allows
    }
  }

  effective_app_settings = {
    for k, v in local.services :
    k => merge(
      v.runtime == "java" ? local.java_app_settings : local.python_app_settings,
      try(local.service_overrides[k].app_settings, {}),
    )
  }
}
