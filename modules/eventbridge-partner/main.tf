# Events from a SaaS partner (Stripe, say) into a Lambda: the partner event bus for the partner's event source, a
# rule, and the function as its target. The partner must create the event source in this account and region first
# (in Stripe: an Amazon EventBridge event destination); the bus takes the source's name.
resource "aws_cloudwatch_event_bus" "this" {
  name              = var.event_source_name
  event_source_name = var.event_source_name
}

resource "aws_cloudwatch_event_rule" "this" {
  name           = var.name
  event_bus_name = aws_cloudwatch_event_bus.this.name
  event_pattern  = jsonencode(var.event_pattern)
}

resource "aws_cloudwatch_event_target" "this" {
  rule           = aws_cloudwatch_event_rule.this.name
  event_bus_name = aws_cloudwatch_event_bus.this.name
  arn            = var.function_arn
}

# Only this rule may invoke the function.
resource "aws_lambda_permission" "this" {
  statement_id  = "eventbridge-${var.name}"
  action        = "lambda:InvokeFunction"
  function_name = var.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.this.arn
}
