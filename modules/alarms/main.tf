# One SNS topic that emails var.emails, and CloudWatch alarms on existing metrics that notify it on alarm and recovery.
# shortcut: the topic is unencrypted, since CloudWatch can't publish to a topic under the AWS-managed aws/sns key; use a
# customer-managed key that grants cloudwatch.amazonaws.com when alerts may carry anything sensitive.
resource "aws_sns_topic" "this" {
  name = var.name
}

# Each address gets a confirmation email from AWS and receives nothing until it's confirmed.
resource "aws_sns_topic_subscription" "email" {
  for_each  = toset(var.emails)
  topic_arn = aws_sns_topic.this.arn
  protocol  = "email"
  endpoint  = each.value
}

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each            = var.alarms
  alarm_name          = "${var.name}-${each.key}"
  alarm_description   = each.value.description
  namespace           = each.value.namespace
  metric_name         = each.value.metric_name
  dimensions          = each.value.dimensions
  statistic           = each.value.statistic
  period              = each.value.period
  evaluation_periods  = each.value.evaluation_periods
  datapoints_to_alarm = each.value.datapoints_to_alarm
  threshold           = each.value.threshold
  comparison_operator = each.value.comparison_operator
  treat_missing_data  = each.value.treat_missing_data
  alarm_actions       = [aws_sns_topic.this.arn]
  ok_actions          = [aws_sns_topic.this.arn]
}
