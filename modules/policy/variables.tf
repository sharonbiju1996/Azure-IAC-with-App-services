variable "resource_group_names" {
  description = "Resource group names to apply every policy to. Each policy is assigned once per RG in this list."
  type        = list(string)
}
