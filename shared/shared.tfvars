environment = "shared"
location    = "Central India"

# Locks require Owner / User Access Administrator on the sub. Flip back to
# true once the apply principal is elevated.
create_management_locks = false

# Log Analytics + Application Insights
log_analytics_workspace_name = "log-emr-shared-001"
app_insights_name            = "appi-emr-shared-001"
log_retention_in_days        = 30

# APIM
apim_name                    = "apim-careforz-001"
apim_sku_tier                = "Developer"
apim_publisher_email         = "admin@careforz.com"
apim_publisher_name          = "careforz Platform"
apim_enable_managed_identity = false

# Per-API validate-jwt policy targets the EMR app registration in the
# myh tenant. Login is the auth entry point and stays unauthenticated;
# every other API requires a valid JWT with this aud claim.
apim_jwt_tenant_id = "fc9d8893-8e6f-4891-b84e-a03b5a331e83"
apim_jwt_client_id = "beeb904c-80ec-4013-abbd-2238da1f3cba"

apim_apis = {
  "login-api" = {
    display_name     = "Login Service"
    path             = "api/login"
    backend_hostname = "app-carefronz-emr-dev-login.azurewebsites.net"
    jwt_required     = false
  }
  "hospital-api" = {
    display_name     = "Hospital Management"
    path             = "api/hospital"
    backend_hostname = "app-carefronz-emr-dev-hospital-management.azurewebsites.net"
  }
  "billing-api" = {
    display_name     = "Billing Management"
    path             = "api/billing"
    backend_hostname = "app-carefronz-emr-dev-billing-management.azurewebsites.net"
  }
  "user-management-api" = {
    display_name     = "User Management"
    path             = "api/user"
    backend_hostname = "app-carefronz-emr-dev-user-management.azurewebsites.net"
  }
  "op-registration-api" = {
    display_name     = "OP Registration"
    path             = "api/registration"
    backend_hostname = "app-carefronz-emr-dev-op-registration.azurewebsites.net"
  }
  "op-consultation-api" = {
    display_name     = "OP Consultation"
    path             = "api/consultation"
    backend_hostname = "app-carefronz-emr-dev-op-consultation.azurewebsites.net"
  }
  "audit-api" = {
    display_name     = "Audit Service"
    path             = "api/audit"
    backend_hostname = "app-carefronz-emr-dev-audit-service.azurewebsites.net"
  }
  "notification-api" = {
    display_name     = "Notification Service"
    path             = "api/notification"
    backend_hostname = "app-carefronz-emr-dev-notification-service.azurewebsites.net"
  }
  "queue-api" = {
    display_name     = "Queue Management"
    path             = "api/queue"
    backend_hostname = "app-carefronz-emr-dev-queue-management.azurewebsites.net"
  }
  "file-api" = {
    display_name     = "File Management"
    path             = "api/file"
    backend_hostname = "app-carefronz-emr-dev-file-management.azurewebsites.net"
  }
  "abdm-m1-api" = {
    display_name     = "ABDM M1"
    path             = "api/abdm/m1"
    backend_hostname = "app-carefronz-emr-dev-abdm-m1.azurewebsites.net"
  }
  "abdm-m2-api" = {
    display_name     = "ABDM M2"
    path             = "api/abdm/m2"
    backend_hostname = "app-carefronz-emr-dev-abdm-m2.azurewebsites.net"
  }
  "abdm-m3-api" = {
    display_name     = "ABDM M3"
    path             = "api/abdm/m3"
    backend_hostname = "app-carefronz-emr-dev-abdm-m3.azurewebsites.net"
  }
}

# Front Door
frontdoor_name            = "afd-careforz-001"
waf_mode                  = "Prevention"
custom_domain_host_name   = "*.careforz.com"
keyvault_certificate_name = "myh-wildcard-cert"

# Notifications
alert_email            = "alerts@careforz.com"
security_contact_email = "security@careforz.com"

# ---------------------------------------------------------------------------
# Front Door upstream deps are null by default so this stack validates and
# applies incrementally. Fill these in once the KV and storage that back FD
# are in place, and Front Door will light up.
# ---------------------------------------------------------------------------
frontdoor_keyvault_id           = null
frontdoor_keyvault_uri          = null
frontdoor_storage_account_id    = null
frontdoor_storage_blob_hostname = null
frontdoor_enable_custom_domain  = false
