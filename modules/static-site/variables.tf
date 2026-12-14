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
  description = "Optional custom domain, e.g. { name = \"app.example.com\" }. zone_name defaults to name (the site at its zone's apex); the zone must be in this account."
  type = object({
    name      = string
    zone_name = optional(string)
  })
  default = null
}

variable "spa_fallback" {
  description = "Serve /index.html for paths without a file extension (a CloudFront Function), for apps with client-side routing."
  type        = bool
  default     = false
}

variable "api_endpoint" {
  description = "Optional HTTP API endpoint (https://<id>.execute-api.<region>.amazonaws.com) to serve under /api/* on the site's own domain. The /api prefix is stripped, so the API's routes stay /photos etc."
  type        = string
  default     = null
}
