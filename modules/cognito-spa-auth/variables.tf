variable "name" {
  description = "User pool and app client name."
  type        = string
}

variable "domain_prefix" {
  description = "Hosted UI prefix: https://<prefix>.auth.<region>.amazoncognito.com. Unique per region; may not contain aws, amazon or cognito."
  type        = string
}

variable "callback_urls" {
  description = "Allowed sign-in redirect and sign-out URLs (https, or http://localhost for dev)."
  type        = list(string)
  validation {
    condition     = length(var.callback_urls) > 0
    error_message = "At least one callback URL is required."
  }
}
