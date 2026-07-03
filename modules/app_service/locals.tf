locals {
  common_tags = merge(var.tags, {
    managed_by = "terraform"
    module     = "app_service"
  })

  java_services_a = [
    "login", "user-management", "hospital-management", "op-registration",
    "op-consultation", "billing-management", "file-management", "queue-management",
    "health-repo-service",
  ]
  java_services_b = [
    "notification-service", "audit-service", "abdm-m1", "abdm-m2", "abdm-m3",
    "terminology-proxy", "patient-service", "investigation",
  ]
  java_services   = concat(local.java_services_a, local.java_services_b)
  python_services = []
  node_services   = ["abdm-m1-ui"]

  docker_services = {
    "python-ai" = {
      docker_image_name = "acremrcfdev.azurecr.io/ai-doctor-assistant:${var.environment}"
      health_check_path = "/healthz"
    }
  }

  services = merge(
    { for s in local.java_services : s => {
      runtime           = "java"
      health_check_path = "/actuator/health"
      docker_image_name = null
    } },
    { for s in local.node_services : s => {
      runtime           = "node"
      health_check_path = "/index.html"
      docker_image_name = null
    } },
    { for s, cfg in local.docker_services : s => {
      runtime           = "docker"
      health_check_path = cfg.health_check_path
      docker_image_name = cfg.docker_image_name
    } },
  )

  # Base App Insights settings — applied to ALL services
  app_insights_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING           = var.app_insights_connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY                  = var.app_insights_instrumentation_key
    ApplicationInsightsAgent_EXTENSION_VERSION      = "~3"
    DiagnosticServices_EXTENSION_VERSION            = "~3"
    InstrumentationEngine_EXTENSION_VERSION         = "disabled"
    SnapshotDebugger_EXTENSION_VERSION              = "disabled"
    XDT_MicrosoftApplicationInsights_BaseExtensions = "disabled"
    XDT_MicrosoftApplicationInsights_Mode           = "recommended"
    XDT_MicrosoftApplicationInsights_PreemptSdk     = "disabled"
    APPINSIGHTS_PROFILERFEATURE_VERSION             = "1.0.0"
    APPINSIGHTS_SNAPSHOTFEATURE_VERSION             = "1.0.0"
    APPLICATIONINSIGHTS_CONFIGURATION_CONTENT       = ""
  }

  java_app_settings = merge(local.app_insights_settings, {
    SPRING_PROFILES_ACTIVE          = var.environment
    WEBSITE_DNS_SERVER              = "168.63.129.16"
    WEBSITE_ENABLE_SYNC_UPDATE_SITE = "true"
    SERVER_PORT                     = "80"
    WEBSITES_PORT                   = "80"
    PORT                            = "80"
  })

  python_app_settings = merge(local.app_insights_settings, {
    WEBSITE_DNS_SERVER              = "168.63.129.16"
    WEBSITE_ENABLE_SYNC_UPDATE_SITE = "true"
  })

  service_overrides = {
    login = {
      app_settings = {
        SERVER_PORT                                = "8083"
        WEBSITES_PORT                              = "8083"
        PORT                                       = "8083"
        SPRING_CLOUD_AZURE_KEYVAULT_SECRET_ENABLED = "true"
        WEBSITE_CONTAINER_START_TIME_LIMIT         = "600"
      }
      app_command_line = "java -jar /home/site/wwwroot/login-0.0.1.jar --server.port=8083"
      extra_ip_allows  = concat(var.login_extra_ip_allows, var.global_extra_ip_allows)
    }
    user-management = {
      app_settings = {
        JAVA_OPTS                       = "-Xmx1024m"
        WEBSITE_ENABLE_SYNC_UPDATE_SITE = "true"
      }
      app_command_line = "java -jar /home/site/wwwroot/user_management-0.0.1-SNAPSHOT.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    hospital-management = {
      app_settings = {
        JAVA_OPTS = "-Dserver.port=8080 -Xms512m -Xmx1024m"
      }
      app_command_line = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    op-registration = {
      app_settings = {
        SPRING_CLOUD_AZURE_PROFILE_TENANT_ID = "fc9d8893-8e6f-4891-b84e-a03b5a331e83"
        WEBSITES_CONTAINER_START_TIME_LIMIT  = "1800"
        JAVA_OPTS                            = "-Dserver.port=8080 -Xms256m -Xmx512m"
      }
      app_command_line = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    op-consultation = {
      app_settings = {
        JAVA_OPTS = "-Dserver.port=8080 -Xms256m -Xmx512m -XX:MetaspaceSize=96m -XX:MaxMetaspaceSize=192m -XX:+UseSerialGC"
      }
      app_command_line = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    billing-management = {
      app_settings = {
        WEBSITES_CONTAINER_START_TIME_LIMIT = "1800"
        APPLICATIONINSIGHTS_ENABLE_AGENT    = "true"
        JAVA_OPTS                           = "-Xmx1024m"
        SERVER_PORT                         = "80"
        PORT                                = "8080"
        WEBSITES_PORT                       = "8080"
      }
      app_command_line = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    file-management = {
      app_settings = {
        WEBSITES_CONTAINER_START_TIME_LIMIT = "1800"
        JAVA_OPTS                           = "-Xmx1024m"
      }
      app_command_line = "java -jar /home/site/wwwroot/file_management-0.0.1-SNAPSHOT.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    queue-management = {
      app_settings = {
        SPRING_REDIS_SSL                = "true"
        JAVA_OPTS                       = "-Dserver.port=8080 -Xms256m -Xmx512m"
        WEBSITE_ENABLE_SYNC_UPDATE_SITE = "true"
      }
      app_command_line = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    audit-service = {
      app_settings = {
        JAVA_OPTS = "-Dserver.port=8080 -Xms256m -Xmx512m -XX:MetaspaceSize=96m -XX:MaxMetaspaceSize=192m -XX:+UseSerialGC"
      }
      app_command_line  = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows   = var.global_extra_ip_allows
      health_check_path = "/api/health-check"
    }
    health-repo-service = {
      app_settings = {
        SPRING_REDIS_SSL                = "true"
        SPRING_DATA_REDIS_SSL_ENABLED   = "true"
        MANAGEMENT_HEALTH_REDIS_ENABLED = "false"
      }
      app_command_line = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    abdm-m1 = {
      app_settings = {
        JAVA_OPTS = "-Dserver.port=8080 -Xms256m -Xmx512m -XX:MetaspaceSize=96m -XX:MaxMetaspaceSize=192m -XX:+UseSerialGC"
      }
      app_command_line  = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows   = var.global_extra_ip_allows
      health_check_path = "/api/health-check"
    }
    abdm-m2 = {
      app_settings     = {}
      app_command_line = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    abdm-m3 = {
      app_settings = {
        WEBSITES_CONTAINER_START_TIME_LIMIT = "1800"
        JAVA_OPTS                           = "-Xmx1024m"
      }
      app_command_line = "java -jar /home/site/wwwroot/abham3-0.0.1-SNAPSHOT.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    terminology-proxy = {
      app_settings = {
        SERVER_PORT                          = "8085"
        WEBSITES_PORT                        = "8085"
        PORT                                 = "8085"
        JAVA_OPTS                            = "-Dserver.port=8085 -Xms256m -Xmx512m -XX:MetaspaceSize=96m -XX:MaxMetaspaceSize=192m -XX:+UseSerialGC"
        SPRING_CLOUD_AZURE_PROFILE_TENANT_ID = "fc9d8893-8e6f-4891-b84e-a03b5a331e83"
      }
      app_command_line  = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows   = var.global_extra_ip_allows
      health_check_path = "/api/health-check"
    }
    notification-service = {
      app_settings = {
        JAVA_OPTS     = "-Xmx1024m"
        SERVER_PORT   = "80"
        PORT          = "8080"
        WEBSITES_PORT = "8080"
      }
      app_command_line = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    patient-service = {
      app_settings = {
        JAVA_OPTS                            = "-Dserver.port=8080 -Xms256m -Xmx512m -XX:MetaspaceSize=96m -XX:MaxMetaspaceSize=192m -XX:+UseSerialGC"
        SERVER_PORT                          = "8080"
        WEBSITES_PORT                        = "8080"
        PORT                                 = "8080"
        SPRING_CLOUD_AZURE_PROFILE_TENANT_ID = "fc9d8893-8e6f-4891-b84e-a03b5a331e83"
        UPLOAD_LINK_BASE_URL                 = "https://chh.io/u"
      }
      app_command_line  = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows   = var.global_extra_ip_allows
      health_check_path = "/actuator/health"
    }
    investigation = {
      app_settings = {
        JAVA_OPTS                            = "-Dserver.port=8080 -Xms512m -Xmx1024m -XX:MetaspaceSize=128m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC"
        SPRING_CLOUD_AZURE_PROFILE_TENANT_ID = "fc9d8893-8e6f-4891-b84e-a03b5a331e83"
      }
      app_command_line = "java -jar /home/site/wwwroot/app.jar"
      extra_ip_allows  = var.global_extra_ip_allows
    }
    abdm-m1-ui = {
      app_settings = {
        REACT_APP_API_URL            = "https://apim-careforz-001.azure-api.net/api/abdm/m1"
        WEBSITE_NODE_DEFAULT_VERSION = "~18"
      }
      app_command_line  = ""
      extra_ip_allows   = var.global_extra_ip_allows
      health_check_path = "/index.html"
    }
    python-ai = {
      app_settings = {
        ENV                = "dev"
        SNOWSTORM_BASE_URL = "http://20.75.245.143:8080/MAIN"
        SPEECH_REGION      = "centralindia"
        OPENAI_API_KEY     = "@Microsoft.KeyVault(VaultName=kv-carefronz-dev-001;SecretName=OPENAI-API-KEY)"
        SPEECH_KEY         = "@Microsoft.KeyVault(VaultName=kv-carefronz-dev-001;SecretName=SPEECH-KEY)"
      }
      extra_ip_allows = var.global_extra_ip_allows
    }
  }

  node_app_settings = merge(local.app_insights_settings, {
    WEBSITE_DNS_SERVER               = "168.63.129.16"
    WEBSITE_ENABLE_SYNC_UPDATE_SITE  = "true"
    APPLICATIONINSIGHTS_ENABLE_AGENT = "true"
  })

  effective_app_settings = {
    for k, v in local.services :
    k => merge(
      v.runtime == "java" ? local.java_app_settings : (v.runtime == "node" ? local.node_app_settings : local.python_app_settings),
      try(local.service_overrides[k].app_settings, {}),
    )
  }
}
