locals {
  subscription_id           = data.azurerm_client_config.current.subscription_id
  policy_definition_id_base = "/providers/Microsoft.Authorization/policyDefinitions"

  # All RG-scoped built-in policies to enforce, keyed by a short slug used
  # as the assignment name (unique within each RG, safely under 64 chars).
  #
  # parameters is the raw map that gets jsonencode'd into the assignment's
  # `parameters` argument. Shape: { <paramName> = { value = <val> } }.
  policies = {
    "storage-https" = {
      display_name  = "Secure transfer to storage accounts (HTTPS only)"
      definition_id = "${local.policy_definition_id_base}/404c3081-a854-4457-ae30-26a93ef643f9"
      parameters    = { effect = { value = "Deny" } }
    }

    "kv-soft-delete" = {
      display_name  = "Key Vault soft-delete enabled"
      definition_id = "${local.policy_definition_id_base}/1e66c121-a66a-4b1f-9b83-0fd99bf0fc2d"
      parameters    = { effect = { value = "Deny" } }
    }

    "kv-purge-protection" = {
      display_name  = "Key Vault purge protection enabled"
      definition_id = "${local.policy_definition_id_base}/a8793640-60f7-487c-b5c3-1d37215905c4"
      parameters    = { effect = { value = "Audit" } }
    }

    "diag-keyvault" = {
      display_name  = "Diagnostic settings for Key Vault → Log Analytics"
      definition_id = "${local.policy_definition_id_base}/cf820ca0-f99e-4f3e-84fb-66e913812d21"
      parameters    = { effect = { value = "AuditIfNotExists" } }
    }

    "diag-servicebus" = {
      display_name  = "Diagnostic settings for Service Bus → Log Analytics"
      definition_id = "${local.policy_definition_id_base}/f8d36e2f-389b-4ee4-898d-21aeb69a0f45"
      parameters    = { effect = { value = "AuditIfNotExists" } }
    }

    # "Require a tag on resources" (871b6d14) has effect=Deny hardcoded in the
    # built-in definition, so parameters carry tagName only.
    "tag-environment" = {
      display_name  = "Require tag: environment"
      definition_id = "${local.policy_definition_id_base}/871b6d14-10aa-478d-b590-94f262ecfa99"
      parameters    = { tagName = { value = "environment" } }
    }

    "tag-managed-by" = {
      display_name  = "Require tag: managed_by"
      definition_id = "${local.policy_definition_id_base}/871b6d14-10aa-478d-b590-94f262ecfa99"
      parameters    = { tagName = { value = "managed_by" } }
    }

    "tag-project" = {
      display_name  = "Require tag: project"
      definition_id = "${local.policy_definition_id_base}/871b6d14-10aa-478d-b590-94f262ecfa99"
      parameters    = { tagName = { value = "project" } }
    }

    "pg-geo-backup" = {
      display_name  = "PostgreSQL should use geo-redundant backup"
      definition_id = "${local.policy_definition_id_base}/48af4db5-9b8b-401c-8e74-076be876a430"
      parameters    = { effect = { value = "Audit" } }
    }

    "defender-databases" = {
      display_name  = "Microsoft Defender for databases should be enabled"
      definition_id = "${local.policy_definition_id_base}/7fe3b40f-802b-4cdd-8bd4-fd799c948cc2"
      parameters    = { effect = { value = "AuditIfNotExists" } }
    }
  }

  # Flatten the (policy × rg) cross-product into a single map keyed by
  # "<policy_slug>--<rg_name>", so one azurerm_resource_group_policy_assignment
  # block with for_each creates every assignment.
  assignments = {
    for pair in setproduct(keys(local.policies), var.resource_group_names) :
    "${pair[0]}--${pair[1]}" => {
      policy_key = pair[0]
      rg_name    = pair[1]
      rg_id      = "/subscriptions/${local.subscription_id}/resourceGroups/${pair[1]}"
      policy     = local.policies[pair[0]]
    }
  }
}
