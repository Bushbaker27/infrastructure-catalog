output "user_pool_id" {
  description = "User pool id (for aws cognito-idp admin-create-user)."
  value       = aws_cognito_user_pool.this.id
}

output "issuer" {
  description = "OIDC issuer URL; give it to each app's JWT authorizer."
  value       = "https://${aws_cognito_user_pool.this.endpoint}"
}

output "client_ids" {
  description = "App client id per app; also each app's JWT audience."
  value       = { for k, c in aws_cognito_user_pool_client.this : k => c.id }
}

output "domain_url" {
  description = "Login page base URL."
  value       = local.custom ? "https://${var.custom_domain.name}" : "https://${var.domain_prefix}.auth.${data.aws_region.current.region}.amazoncognito.com"
}

output "directory_reader_role_arn" {
  description = "Role the directory_readers assume to list users; null without directory_readers."
  value       = one(aws_iam_role.directory_reader[*].arn)
}
