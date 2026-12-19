# alarms module

An SNS topic that emails a list of addresses, and CloudWatch alarms on existing metrics (for example `AWS/Lambda`
`Errors`) that notify it when they go into alarm and when they recover. Each address must confirm the subscription
email from AWS before alerts arrive.

Cost: $0.10 a month per standard alarm; the first 1,000 emails a month are free.
