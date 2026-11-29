output "api_url" {
  description = "Base URL of the API."
  value       = aws_apigatewayv2_stage.this.invoke_url
}

output "function_name" {
  description = "Lambda function name."
  value       = aws_lambda_function.this.function_name
}
