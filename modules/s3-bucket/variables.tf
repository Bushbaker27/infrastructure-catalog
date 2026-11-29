variable "name" {
  description = "Globally unique bucket name."
  type        = string
}

variable "versioning" {
  description = "Keep old versions of overwritten/deleted objects for noncurrent_version_days."
  type        = bool
  default     = true
}

variable "noncurrent_version_days" {
  description = "Days to keep noncurrent versions (the undo window for deletes) when versioning is on."
  type        = number
  default     = 30
}

variable "cors_allowed_origins" {
  description = "Browser origins allowed to use presigned URLs against this bucket. Empty = no CORS."
  type        = list(string)
  default     = []
}
