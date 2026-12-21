# ses-identity

A domain that sends through Amazon SES: the domain identity with Easy DKIM, a custom MAIL FROM subdomain (MX and
SPF) and a DMARC record, all written to a Route 53 zone in the same account. No terraform-aws-modules equivalent
exists. Free; sending is billed per message. A new account's SES starts in the sandbox (verified recipients only);
production access is requested in the console.

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `domain` | `string` | | Domain to send from. |
| `zone_name` | `string` | the domain | Zone that holds the records. |
| `mail_from_subdomain` | `string` | `"mail"` | MAIL FROM label under the domain. |
| `dmarc_policy` | `string` | `"none"` | `none`, `quarantine` or `reject`. |

| Output | Description |
|--------|-------------|
| `identity_arn` | Identity ARN, for `ses:SendEmail` policies. |
| `domain` | The sending domain. |
