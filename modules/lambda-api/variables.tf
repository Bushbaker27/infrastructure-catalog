variable "name" {
  description = "Name for the function, role, API and log group."
  type        = string
}

variable "source_dir" {
  description = "Absolute path of the directory to zip as the function code."
  type        = string
}

variable "handler" {
  description = "Function entrypoint, e.g. app.handler."
  type        = string
}

variable "runtime" {
  description = "Lambda runtime."
  type        = string
  default     = "python3.13"
}

variable "memory_size" {
  description = "Function memory in MB."
  type        = number
  default     = 256
}

variable "timeout" {
  description = "Function timeout in seconds."
  type        = number
  default     = 10
}

variable "environment" {
  description = "Function environment variables."
  type        = map(string)
  default     = {}
}

variable "policy_json" {
  description = "Inline IAM policy for the function role (besides CloudWatch Logs). null = none."
  type        = string
  default     = null
}

variable "routes" {
  description = "Route keys sent to the function, all behind the JWT authorizer, e.g. [\"GET /photos\"]."
  type        = list(string)
}

variable "jwt_issuer" {
  description = "JWT issuer URL."
  type        = string
}

variable "jwt_audience" {
  description = "Accepted JWT audiences / client ids."
  type        = list(string)
}

variable "cors_allow_origins" {
  description = "Browser origins allowed to call the API."
  type        = list(string)
}

variable "log_retention_days" {
  description = "CloudWatch log retention."
  type        = number
  default     = 30
}

variable "throttle_rate" {
  description = "Steady-state requests per second for the whole API (cost guard)."
  type        = number
  default     = 10
}

variable "throttle_burst" {
  description = "Burst request limit for the whole API."
  type        = number
  default     = 20
}
