output "user_pool_id" {
  description = "User pool id (for aws cognito-idp admin-create-user)."
  value       = aws_cognito_user_pool.this.id
}

output "client_id" {
  description = "App client id, also the JWT audience."
  value       = aws_cognito_user_pool_client.this.id
}

output "issuer" {
  description = "OIDC issuer URL."
  value       = "https://${aws_cognito_user_pool.this.endpoint}"
}

output "domain_url" {
  description = "Hosted UI base URL."
  value       = "https://${aws_cognito_user_pool_domain.this.domain}.auth.${data.aws_region.current.region}.amazoncognito.com"
}
