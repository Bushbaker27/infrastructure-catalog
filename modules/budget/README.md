# budget

Monthly cost budget with email alerts. Applied in the management account it covers every account in the
organization (consolidated billing). No terraform-aws-modules equivalent exists.

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `name` | `string` | | Budget name. |
| `limit_usd` | `number` | | Monthly limit in USD. |
| `emails` | `list(string)` | | Alert recipients. |
| `actual_thresholds` | `list(number)` | `[80, 100]` | Percent of limit, actual spend. |
| `forecast_thresholds` | `list(number)` | `[100]` | Percent of limit, forecasted month-end spend. |

| Output | Description |
|--------|-------------|
| `budget_name` | Budget name. |
