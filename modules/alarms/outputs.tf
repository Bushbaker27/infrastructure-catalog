output "topic_arn" {
  description = "The alert topic, for other alarms or notifications to publish to."
  value       = aws_sns_topic.this.arn
}
