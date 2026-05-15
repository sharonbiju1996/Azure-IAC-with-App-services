variable "location" {
  description = "Location for the continuous-export automation resource."
  type        = string
}

variable "resource_group_name" {
  description = "RG that will hold the continuous-export automation resource (typically the monitor RG)."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID. Used as Defender default workspace AND as continuous-export target."
  type        = string
}

variable "security_contact_email" {
  description = "Email address for Defender for Cloud security alert notifications."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
