locals {
  common_tags = merge(var.tags, {
    managed_by = "terraform"
    module     = "frontdoor"
  })

  # Strip protocol from APIM gateway URL to get the bare hostname.
  apim_hostname = trimprefix(var.apim_gateway_url, "https://")

  # WAF policy names must be alphanumeric only (no hyphens).
  waf_policy_name = "waf${replace(var.name, "-", "")}"

  # Standard MIME types for static asset compression.
  compressed_content_types = [
    "text/html",
    "text/css",
    "text/plain",
    "text/xml",
    "application/javascript",
    "application/json",
    "application/xml",
    "image/svg+xml",
  ]
}
