# dynamodb-table unit

On-demand table via [terraform-aws-modules/dynamodb-table](https://registry.terraform.io/modules/terraform-aws-modules/dynamodb-table/aws/5.5.1),
with point-in-time recovery and deletion protection on by default.

```hcl
unit "table" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/dynamodb-table?ref=units/dynamodb-table/v1.0.0"
  path   = "table"
  values = {
    name          = "transfers"
    hash_key      = "transferId"
    attributes    = [{ name = "transferId", type = "S" }]
    ttl_attribute = "ttl"
  }
}
```

Optional `global_secondary_indexes` (v1.1.0): a list of `{ name, hash_key, range_key, projection_type, non_key_attributes }`.
List each index key in `attributes` too. Items missing an index's keys are left out of it (a sparse index).

Outputs: `dynamodb_table_id`, `dynamodb_table_arn`.
