# eventbridge-partner unit

Sends a partner's events from its EventBridge partner event source to a `lambda-function` unit
(see the [module](../../modules/eventbridge-partner/README.md)).

```hcl
unit "stripe_events" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/eventbridge-partner?ref=units/eventbridge-partner/v1.0.0"
  path   = "stripe-events"
  values = {
    name              = "stripe-events"
    event_source_name = "aws.partner/stripe.com/ed_123" # from the Stripe event destination
    event_pattern     = { detail = { type = ["invoice.paid", "invoice.payment_failed"] } }
    function_path     = "../api"
  }
}
```
