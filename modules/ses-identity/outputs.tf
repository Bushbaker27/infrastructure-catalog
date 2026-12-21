output "identity_arn" {
  description = "SES identity ARN, for ses:SendEmail policies."
  value       = aws_sesv2_email_identity.this.arn
}

output "domain" {
  description = "The sending domain."
  value       = aws_sesv2_email_identity.this.email_identity
}
