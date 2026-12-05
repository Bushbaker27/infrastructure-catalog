variable "repositories" {
  description = "GitHub repositories allowed to deploy, exactly as they appear in the token sub claim: owner/name, or owner@<id>/name@<id> when the repo uses immutable subjects (gh api repos/<owner>/<name>/actions/oidc/customization/sub)."
  type        = list(string)
  validation {
    condition     = length(var.repositories) > 0 && alltrue([for r in var.repositories : can(regex("^[A-Za-z0-9_.-]+(@[0-9]+)?/[A-Za-z0-9_.-]+(@[0-9]+)?$", r))])
    error_message = "repositories must be owner/name or owner@id/name@id entries, no wildcards."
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
