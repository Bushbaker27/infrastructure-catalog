variable "name" {
  description = "User pool name."
  type        = string
}

variable "clients" {
  description = "One app client per app: { <app> = { callback_urls = [...] } }. Sign-in and sign-out return to callback_urls."
  type = map(object({
    callback_urls      = list(string)
    scopes             = optional(list(string), ["openid", "email"])
    refresh_token_days = optional(number, 30) # longest a sign-in lasts without signing in again
  }))
  validation {
    condition     = alltrue([for c in values(var.clients) : length(c.callback_urls) > 0])
    error_message = "Every client needs at least one callback URL."
  }
}

variable "domain_prefix" {
  description = "Login page prefix when custom_domain is null: https://<prefix>.auth.<region>.amazoncognito.com. May not contain aws, amazon or cognito."
  type        = string
  default     = null
}

variable "custom_domain" {
  description = "Custom login domain, e.g. { name = \"login.example.com\" }. zone_name defaults to the parent of name; the zone must be in this account and the parent name must already resolve (Cognito checks)."
  type = object({
    name      = string
    zone_name = optional(string)
  })
  default = null
}

variable "mfa_configuration" {
  description = "OFF, OPTIONAL or ON (TOTP apps)."
  type        = string
  default     = "OPTIONAL"
}

variable "custom_attributes" {
  description = "Custom string attributes, read as custom:<name> in tokens. Admin-set only. Cannot be removed once created."
  type        = list(string)
  default     = []
}

variable "groups" {
  description = "Group names. Members' access and id tokens carry them in cognito:groups, e.g. for an app's admin check. Membership is managed outside Terraform (aws cognito-idp admin-add-user-to-group)."
  type        = list(string)
  default     = []
}

variable "directory_readers" {
  description = "IAM role ARNs, in any account, that may assume <name>-directory-reader to list the pool's users (names and emails), e.g. an app's admin view. Empty: no role."
  type        = list(string)
  default     = []
  validation {
    condition     = alltrue([for a in var.directory_readers : can(regex("^arn:aws:iam::[0-9]{12}:role/.+$", a))])
    error_message = "Each directory reader is an IAM role ARN."
  }
}

variable "favicon_svg" {
  description = "Login page tab icon: the text of a square SVG, e.g. file(\"favicon.svg\"). Moves the login page from the classic hosted UI to managed login (a new look), which needs the Essentials or Plus plan. Null: classic, no icon."
  type        = string
  default     = null
}

variable "background_file" {
  description = "Login page background: absolute path of an SVG under 1 MB, scaled to cover the page. A path, not the text, because Terragrunt passes inputs as environment variables (128 KB at most). Turns on managed login, like favicon_svg. Null: Cognito's default."
  type        = string
  default     = null
}

variable "form_background_file" {
  description = "Sign-in form background: absolute path of an SVG under 1 MB. On phones Cognito stretches the form over the whole screen, so this is all that shows there. Turns on managed login. Null: plain."
  type        = string
  default     = null
}
