variable "domain" {
  description = "Domain to send from, e.g. photos.example.com."
  type        = string
}

variable "zone_name" {
  description = "Route 53 zone in this account that holds the records. Default: the domain itself."
  type        = string
  default     = null
}

variable "mail_from_subdomain" {
  description = "Custom MAIL FROM label under the domain (bounce address), so SPF aligns with the domain."
  type        = string
  default     = "mail"
}

variable "dmarc_policy" {
  description = "DMARC policy: none (monitor), quarantine or reject."
  type        = string
  default     = "none"
  validation {
    condition     = contains(["none", "quarantine", "reject"], var.dmarc_policy)
    error_message = "dmarc_policy must be none, quarantine or reject."
  }
}
