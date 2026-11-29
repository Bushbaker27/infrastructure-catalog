# dummy

Test module. Creates a `terraform_data` resource (state only, nothing in AWS) and reads the caller identity,
so an apply proves the pipeline reached the right account.

| Input | Type | Description |
|-------|------|-------------|
| `text` | `string` | Echoed back as `text`. |

| Output | Description |
|--------|-------------|
| `text` | Echo of `text`. |
| `account_id` | Account the module ran in. |
