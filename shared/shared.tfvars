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
apim_jwt_tenant_id = "eee38d1e-0ec8-4da8-a7a1-9c9b5833b886"
apim_jwt_client_id = "ba514563-1f88-43af-8eed-b2619ae9239e"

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
  "patient-api" = {
    display_name     = "Patient Service"
    path             = "api/patient"
    backend_hostname = "app-carefronz-emr-dev-patient-service.azurewebsites.net"
  }
  "python-ai-api" = {
    display_name     = "Python AI"
    path             = "api/ai"
    backend_hostname = "app-carefronz-emr-dev-python-ai.azurewebsites.net"
  }
  "terminology-api" = {
    display_name     = "Terminology Proxy"
    path             = "api/terminology"
    backend_hostname = "app-carefronz-emr-dev-terminology-proxy.azurewebsites.net"
    jwt_required     = false
  }
  "health-repo-api" = {
    display_name     = "Health Repo Service"
    path             = "api/health-repo"
    backend_hostname = "app-carefronz-emr-dev-health-repo-service.azurewebsites.net"
  }
  "qa-login-api" = {
    display_name     = "[QA] Login Service"
    path             = "api/qa/login"
    backend_hostname = "app-carefronz-emr-qa-login.azurewebsites.net"
    jwt_required     = false
  }
  "qa-hospital-api" = {
    display_name     = "[QA] Hospital Management"
    path             = "api/qa/hospital"
    backend_hostname = "app-carefronz-emr-qa-hospital-management.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-billing-api" = {
    display_name     = "[QA] Billing Management"
    path             = "api/qa/billing"
    backend_hostname = "app-carefronz-emr-qa-billing-management.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-user-management-api" = {
    display_name     = "[QA] User Management"
    path             = "api/qa/user"
    backend_hostname = "app-carefronz-emr-qa-user-management.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-op-registration-api" = {
    display_name     = "[QA] OP Registration"
    path             = "api/qa/registration"
    backend_hostname = "app-carefronz-emr-qa-op-registration.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-op-consultation-api" = {
    display_name     = "[QA] OP Consultation"
    path             = "api/qa/consultation"
    backend_hostname = "app-carefronz-emr-qa-op-consultation.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-audit-api" = {
    display_name     = "[QA] Audit Service"
    path             = "api/qa/audit"
    backend_hostname = "app-carefronz-emr-qa-audit-service.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-notification-api" = {
    display_name     = "[QA] Notification Service"
    path             = "api/qa/notification"
    backend_hostname = "app-carefronz-emr-qa-notification-service.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-queue-api" = {
    display_name     = "[QA] Queue Management"
    path             = "api/qa/queue"
    backend_hostname = "app-carefronz-emr-qa-queue-management.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-file-api" = {
    display_name     = "[QA] File Management"
    path             = "api/qa/file"
    backend_hostname = "app-carefronz-emr-qa-file-management.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-abdm-m1-api" = {
    display_name     = "[QA] ABDM M1"
    path             = "api/qa/abdm/m1"
    backend_hostname = "app-carefronz-emr-qa-abdm-m1.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-abdm-m2-api" = {
    display_name     = "[QA] ABDM M2"
    path             = "api/qa/abdm/m2"
    backend_hostname = "app-carefronz-emr-qa-abdm-m2.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-abdm-m3-api" = {
    display_name     = "[QA] ABDM M3"
    path             = "api/qa/abdm/m3"
    backend_hostname = "app-carefronz-emr-qa-abdm-m3.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-patient-api" = {
    display_name     = "[QA] Patient Service"
    path             = "api/qa/patient"
    backend_hostname = "app-carefronz-emr-qa-patient-service.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-python-ai-api" = {
    display_name     = "[QA] Python AI"
    path             = "api/qa/ai"
    backend_hostname = "app-carefronz-emr-qa-python-ai.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
  "qa-terminology-api" = {
    display_name     = "[QA] Terminology Proxy"
    path             = "api/qa/terminology"
    backend_hostname = "app-carefronz-emr-qa-terminology-proxy.azurewebsites.net"
    jwt_required     = false
  }
  "qa-health-repo-api" = {
    display_name     = "[QA] Health Repo Service"
    path             = "api/qa/health-repo"
    backend_hostname = "app-carefronz-emr-qa-health-repo-service.azurewebsites.net"
    jwt_client_id    = "780937be-b18f-4aa8-bbf8-c964d208a29f"
    jwt_tenant_id    = "b5689f23-9df2-4e5c-9296-fe3684cccbd2"
  }
}

# Front Door
frontdoor_name            = "afd-careforz-001"
waf_mode                  = "Detection"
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

frontdoor_keyvault_id           = "/subscriptions/485bee82-6878-4988-8e70-eedc182e219e/resourceGroups/rg-dev-security/providers/Microsoft.KeyVault/vaults/kv-carefronz-dev-001"
frontdoor_keyvault_uri          = "https://kv-carefronz-dev-001.vault.azure.net/"
frontdoor_storage_account_id    = "/subscriptions/485bee82-6878-4988-8e70-eedc182e219e/resourceGroups/rg-dev-data/providers/Microsoft.Storage/storageAccounts/microfrontendbuildscf001"
frontdoor_storage_blob_hostname = "microfrontendbuildscf001.blob.core.windows.net"
frontdoor_enable_custom_domain  = true
frontdoor_custom_domains = {
  "dev" = "dev.careforz.com"
  "qa"  = "qa.careforz.com"
}


frontdoor_shell_hostname = "app-carefronz-emr-dev-shell.azurewebsites.net"
frontdoor_abha_ui_hostname = "app-carefronz-emr-dev-abdm-m1-ui.azurewebsites.net"

frontdoor_qa_shell_hostname    = "app-carefronz-emr-qa-shell.azurewebsites.net"
frontdoor_abha_qa_hostname     = "app-carefronz-emr-qa-abdm-m1-ui.azurewebsites.net"
frontdoor_patient_dev_hostname = "cfpatientportaldev001.z29.web.core.windows.net"
frontdoor_patient_qa_hostname  = "cfpatientportalqa001.z29.web.core.windows.net"  
entra_verification_txt = "MS=ms23952872"
frontdoor_qa_storage_blob_hostname = "microfrontendbuildsqa.blob.core.windows.net"
