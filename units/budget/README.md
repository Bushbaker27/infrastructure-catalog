# budget unit

Wraps [`modules/budget`](../../modules/budget). Apply from the management account to cover the whole organization.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Budget name. |
| `limit_usd` | yes | Monthly limit in USD. |
| `emails` | yes | Alert recipients. Keep them out of public repos. |
| `actual_thresholds` | no | Default `[80, 100]` (% of limit). |
| `forecast_thresholds` | no | Default `[100]` (% of limit). |

```hcl
unit "budget" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/budget?ref=units/budget/v1.0.0"
  path   = "budget"
  values = { name = "org-monthly", limit_usd = 5, emails = [local.accounts.budget_email] }
}
```
