output "event_bus_arn" {
  description = "The partner event bus."
  value       = aws_cloudwatch_event_bus.this.arn
}

output "rule_arn" {
  description = "The rule that invokes the function."
  value       = aws_cloudwatch_event_rule.this.arn
}
