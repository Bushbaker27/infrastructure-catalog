variable "name" {
  description = "Budget name."
  type        = string
}

variable "limit_usd" {
  description = "Monthly limit in USD."
  type        = number
}

variable "emails" {
  description = "Addresses to alert. Keep them out of public repos."
  type        = list(string)
  validation {
    condition     = length(var.emails) > 0 && alltrue([for e in var.emails : can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", e))])
    error_message = "emails must be a non-empty list of email addresses."
  }
}

variable "actual_thresholds" {
  description = "Alert when actual spend passes these percentages of the limit."
  type        = list(number)
  default     = [80, 100]
}

variable "forecast_thresholds" {
  description = "Alert when forecasted month-end spend passes these percentages of the limit."
  type        = list(number)
  default     = [100]
}
