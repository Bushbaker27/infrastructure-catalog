output "text" {
  description = "Echo of var.text."
  value       = terraform_data.self.output
}

output "account_id" {
  description = "Account the module was applied in."
  value       = data.aws_caller_identity.current.account_id
}
