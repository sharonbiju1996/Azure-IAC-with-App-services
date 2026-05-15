variable "location" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "create_management_locks" {
  description = "Whether to create CanNotDelete locks on the shared RGs. Lock writes require Microsoft.Authorization/locks/write — set false when the runner only has Contributor (not Owner / User Access Administrator)."
  type        = bool
  default     = true
}