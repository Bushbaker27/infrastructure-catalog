# eventbridge-partner module

Delivers a SaaS partner's events (Stripe, say) to a Lambda through Amazon EventBridge: a partner event bus for the
partner's event source, one rule with your event pattern, the function as its target, and a `lambda:InvokeFunction`
permission scoped to that rule. Nothing is public: there is no endpoint to call and no signature to check.

The partner creates the event source in your account and region first (for Stripe, an Amazon EventBridge event
destination with your account id and region). Pass its name (`aws.partner/...`) as `event_source_name`; creating
the bus associates the source. Costs: EventBridge charges per partner event ($1 per million).
