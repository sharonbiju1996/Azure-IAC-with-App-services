variable "create_acr" {
  type    = bool
  default = true
}
variable "acr_name" {
  type    = string
  default = null
}
variable "existing_acr_name" {
  type    = string
  default = null
}
variable "existing_acr_resource_group_name" {
  type    = string
  default = null
}
variable "resource_group_name" {
  type = string
}
variable "location" {
  type = string
}
variable "sku" {
  type    = string
  default = "Basic"
}
variable "admin_enabled" {
  type    = bool
  default = false
}
variable "tags" {
  type    = map(string)
  default = {}
}
