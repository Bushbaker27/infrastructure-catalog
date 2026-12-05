variable "domain_name" {
  description = "Domain to register, e.g. example.com. Registering charges the yearly fee (about $16 for .com)."
  type        = string
}

variable "contact" {
  description = "Registrant, admin and tech contact. phone_number format: +1.5555555555."
  type = object({
    contact_type   = optional(string, "PERSON")
    first_name     = string
    last_name      = string
    email          = string
    phone_number   = string
    address_line_1 = string
    city           = string
    state          = string
    zip_code       = string
    country_code   = string
  })
  sensitive = true
  validation {
    condition     = can(regex("^\\+[0-9]{1,3}\\.[0-9]{4,15}$", var.contact.phone_number))
    error_message = "phone_number must look like +1.5555555555."
  }
}
