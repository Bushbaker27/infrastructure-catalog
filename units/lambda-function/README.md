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
| `bucket_path` | no | Path to an `s3-bucket` unit: grants list/get/put/delete and sets `BUCKET`. |
| `allow_api_gateway` | no | Let HTTP APIs in this account invoke the function. |

Outputs: the module's, e.g. `lambda_function_arn`, `lambda_function_name`.
