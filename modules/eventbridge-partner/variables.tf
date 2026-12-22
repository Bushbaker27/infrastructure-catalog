variable "name" {
  description = "Rule name, unique in the account and region."
  type        = string
}

variable "event_source_name" {
  description = "The partner event source, e.g. aws.partner/stripe.com/ed_123. It must already exist in this account and region (pending is fine)."
  type        = string
  validation {
    condition     = startswith(var.event_source_name, "aws.partner/")
    error_message = "A partner event source name starts with aws.partner/."
  }
}

variable "event_pattern" {
  description = "EventBridge event pattern, as an object, e.g. { detail = { type = [\"invoice.paid\"] } }."
  type        = any
}

variable "function_arn" {
  description = "The Lambda the rule invokes."
  type        = string
}

variable "function_name" {
  description = "Its name, for the invoke permission."
  type        = string
}
