variable "repositories" {
  description = "GitHub repositories (owner/name) allowed to deploy into this account."
  type        = list(string)
  validation {
    condition     = length(var.repositories) > 0 && alltrue([for r in var.repositories : can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", r))])
    error_message = "repositories must be owner/name entries, no wildcards."
  }
}

variable "state_bucket" {
  description = "Terraform state bucket the plan role may read and lock."
  type        = string
}

variable "apply_policy_arns" {
  description = "Managed policies for the apply role, as { name = arn }."
  type        = map(string)
  default     = { AdministratorAccess = "arn:aws:iam::aws:policy/AdministratorAccess" }
}
