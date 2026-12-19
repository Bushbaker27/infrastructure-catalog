# alarms unit

Wraps `modules/alarms`: an email alert topic and CloudWatch alarms on existing metrics.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Topic name and alarm name prefix. |
| `emails` | yes | Addresses to alert (each confirms by email). Keep them out of public repos. |
| `alarms` | yes | Map of short name to `{ description, namespace, metric_name, dimensions, statistic, period, evaluation_periods, datapoints_to_alarm, threshold, comparison_operator, treat_missing_data }`; only `description`, `namespace`, `metric_name` and `threshold` are required. |

Example, any error from a Lambda function within 5 minutes:

```hcl
alarms = {
  api-errors = { description = "The API threw an error.", namespace = "AWS/Lambda", metric_name = "Errors", dimensions = { FunctionName = "my-api" }, threshold = 1 }
}
```

Outputs: `topic_arn`.
