variable "name" {
  description = "Globally unique bucket name, also used to name the CloudFront resources."
  type        = string
}

variable "price_class" {
  description = "CloudFront price class. PriceClass_100 = North America and Europe edges only (cheapest)."
  type        = string
  default     = "PriceClass_100"
}
