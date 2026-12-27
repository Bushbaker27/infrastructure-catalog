# cloudtrail

One organization-wide trail (every account, every region) into a private bucket in the management account, which member
accounts can't turn off or delete. No terraform-aws-modules equivalent exists.

**Cost:** the trail is free: management events only, and the first copy of those costs nothing. S3 charges for storing
and writing the logs. A second trail of management events in any account costs $2.00 per 100,000 events, so don't add
one elsewhere.

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `name` | `string` | | Trail name; the bucket is `<account_id>-<name>`. |
| `retention_days` | `number` | `365` | Logs older than this are deleted. |

| Output | Description |
|--------|-------------|
| `bucket_name` | Bucket holding the logs. |
