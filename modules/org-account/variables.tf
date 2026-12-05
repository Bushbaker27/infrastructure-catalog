variable "name" {
  description = "Account name shown in AWS Organizations."
  type        = string
}

variable "email" {
  description = "Root user email. Must be unique across all of AWS and an inbox you can read."
  type        = string
  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.email))
    error_message = "email must be an email address."
  }
}

variable "parent_id" {
  description = "Organization root or OU id to place the account in. null = the organization root."
  type        = string
  default     = null
}

variable "sso_user_name" {
  description = "IAM Identity Center user name to grant access to the new account."
  type        = string
}

variable "sso_permission_set_name" {
  description = "Permission set to assign to sso_user_name in the new account."
  type        = string
  default     = "AdministratorAccess"
}

variable "sso_group_name" {
  description = "Identity Center group to also grant sso_permission_set_name in the new account. null = user only."
  type        = string
  default     = null
}
