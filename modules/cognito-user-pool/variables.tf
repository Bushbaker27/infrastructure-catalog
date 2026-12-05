variable "name" {
  description = "User pool name."
  type        = string
}

variable "clients" {
  description = "One app client per app: { <app> = { callback_urls = [...] } }. Sign-in and sign-out return to callback_urls."
  type = map(object({
    callback_urls = list(string)
    scopes        = optional(list(string), ["openid", "email"])
  }))
  validation {
    condition     = alltrue([for c in values(var.clients) : length(c.callback_urls) > 0])
    error_message = "Every client needs at least one callback URL."
  }
}

variable "domain_prefix" {
  description = "Login page prefix when custom_domain is null: https://<prefix>.auth.<region>.amazoncognito.com. May not contain aws, amazon or cognito."
  type        = string
  default     = null
}

variable "custom_domain" {
  description = "Custom login domain, e.g. { name = \"login.example.com\", zone_name = \"example.com\" }. The zone must be in this account."
  type = object({
    name                 = string
    zone_name            = string
    create_parent_record = optional(bool, false)
  })
  default = null
}

variable "mfa_configuration" {
  description = "OFF, OPTIONAL or ON (TOTP apps)."
  type        = string
  default     = "OPTIONAL"
}

variable "custom_attributes" {
  description = "Custom string attributes, read as custom:<name> in tokens. Admin-set only. Cannot be removed once created."
  type        = list(string)
  default     = []
}
