variable "name" {
  description = "Trail name. The bucket is <account_id>-<name>."
  type        = string
}

variable "retention_days" {
  description = "Delete logs after this many days, so storage can't grow without bound."
  type        = number
  default     = 365
}
