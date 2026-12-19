# lambda-function unit

Points straight at [terraform-aws-modules/lambda](https://registry.terraform.io/modules/terraform-aws-modules/lambda/aws).
The module zips `source_dir` (and installs a `requirements.txt` if present) at plan time, so `python3` must be on
PATH. arm64, 30-day log retention.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Function name. |
| `source_dir` | yes | Absolute code dir, e.g. `"${get_repo_root()}/backend/src"`. |
| `handler` | yes | e.g. `app.handler`. |
| `runtime` | no | Default `python3.13`. |
| `memory_size` / `timeout` | no | Default `256` / `10`. |
| `environment` | no | Extra env vars. |
| `bucket_path` | no | Path to an `s3-bucket` unit; sets `BUCKET`. |
| `bucket_actions` | no | Granted on that bucket. Default `["s3:ListBucket", "s3:GetObject", "s3:PutObject", "s3:DeleteObject"]`. |
| `table_path` | no | Path to a `dynamodb-table` unit; sets `TABLE`. |
| `table_actions` | no | Granted on that table and its indexes. Default `["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:UpdateItem"]`. |
| `allow_api_gateway` | no | Let HTTP APIs in this account invoke the function. |
| `policy_statements` | no | More permissions, in the module's `policy_statements` map format, e.g. `{ key = { effect = "Allow", actions = ["ssm:GetParameter"], resources = ["arn:aws:ssm:<region>:<account>:parameter/x"] } }`. |
| `extra_inputs` | no | Any other module input, merged last, e.g. `{ logging_log_format = "JSON", logging_application_log_level = "INFO" }`. |

Outputs: the module's, e.g. `lambda_function_arn`, `lambda_function_name`.
