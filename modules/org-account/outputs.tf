output "account_id" {
  description = "New account id."
  value       = aws_organizations_account.this.id
}

output "access_role_arn" {
  description = "Role the management account can assume into the new account."
  value       = "arn:aws:iam::${aws_organizations_account.this.id}:role/${aws_organizations_account.this.role_name}"
}
