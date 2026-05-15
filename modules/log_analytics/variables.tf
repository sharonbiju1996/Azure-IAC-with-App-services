variable "name" {
  description = "Log Analytics workspace name."
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold the workspace (typically the monitor RG)."
  type        = string
}

variable "retention_in_days" {
  description = "Log retention. 30-730. Longer retention costs more."
  type        = number
  default     = 30
  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "retention_in_days must be between 30 and 730."
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}
