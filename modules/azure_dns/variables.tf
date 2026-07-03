variable "zone_name" {
  description = "DNS zone name (e.g. careforz.com)"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for DNS zone"
  type        = string
}

variable "frontdoor_hostname" {
  description = "FrontDoor endpoint hostname for CNAME records"
  type        = string
}

variable "cname_records" {
  description = "Map of subdomain to CNAME target. Key is subdomain (e.g. dev, qa, www)"
  type = map(object({
    ttl    = number
    record = string
  }))
  default = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}


variable "entra_verification_txt" {
  description = "Microsoft Entra domain verification TXT record value (e.g. MS=ms23952872)"
  type        = string
  default     = null
}
