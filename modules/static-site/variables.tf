variable "name" {
  description = "Globally unique bucket name, also used to name the CloudFront resources."
  type        = string
}

variable "price_class" {
  description = "CloudFront price class. PriceClass_100 = North America and Europe edges only (cheapest)."
  type        = string
  default     = "PriceClass_100"
}

variable "domain" {
  description = "Optional custom domain, e.g. { name = \"app.example.com\", zone_name = \"example.com\" }. The zone must be in this account."
  type = object({
    name      = string
    zone_name = string
  })
  default = null
}

variable "spa_fallback" {
  description = "Serve /index.html (200) for paths with no object, for apps with client-side routing."
  type        = bool
  default     = false
}
