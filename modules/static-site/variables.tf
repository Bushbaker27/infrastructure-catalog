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

variable "media" {
  description = "Optional private bucket served on this domain at path_patterns (e.g. [\"/users/*\"]; an object's URL path is its key), readable only with CloudFront signed cookies made with the private half of public_key_pem (RSA 2048, PEM). The key group is named <name>-media. The bucket's policy must allow this account's CloudFront to read (see README)."
  type = object({
    bucket_regional_domain_name = string
    path_patterns               = list(string)
    public_key_pem              = string
  })
  default = null
}

variable "log_bucket" {
  description = "Optional bucket domain name (<bucket>.s3.amazonaws.com) for CloudFront standard logs, under cloudfront/. The bucket needs ACLs enabled (object_ownership = BucketOwnerPreferred) and should expire its objects."
  type        = string
  default     = null
}

variable "api_endpoint" {
  description = "Optional HTTP API endpoint (https://<id>.execute-api.<region>.amazonaws.com) to serve under /api/* on the site's own domain. The /api prefix is stripped, so the API's routes stay /photos etc."
  type        = string
  default     = null
}
