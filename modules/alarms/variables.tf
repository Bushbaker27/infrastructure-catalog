variable "name" {
  description = "Topic name, and the prefix of every alarm name."
  type        = string
}

variable "emails" {
  description = "Addresses to alert. Keep them out of public repos."
  type        = list(string)
  validation {
    condition     = length(var.emails) > 0 && alltrue([for e in var.emails : can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", e))])
    error_message = "emails must be a non-empty list of email addresses."
  }
}

variable "alarms" {
  description = "Alarms by short name (the alarm is named <name>-<key>), each on one existing metric."
  type = map(object({
    description         = string
    namespace           = string
    metric_name         = string
    dimensions          = optional(map(string), {})
    statistic           = optional(string, "Sum")
    period              = optional(number, 300)
    evaluation_periods  = optional(number, 1)
    datapoints_to_alarm = optional(number)
    threshold           = number
    comparison_operator = optional(string, "GreaterThanOrEqualToThreshold")
    treat_missing_data  = optional(string, "notBreaching")
  }))
}
