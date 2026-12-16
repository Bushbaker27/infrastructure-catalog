include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "tfr:///terraform-aws-modules/dynamodb-table/aws?version=5.5.1"
}

inputs = {
  name         = values.name
  billing_mode = "PAY_PER_REQUEST" # no idle cost
  hash_key     = values.hash_key
  range_key    = try(values.range_key, null)
  attributes   = values.attributes # every key attribute, the indexes' included
  # Optional: [{ name, hash_key, range_key, projection_type = "ALL" | "KEYS_ONLY" | "INCLUDE", non_key_attributes }].
  # Items without an index's key attributes are left out of it (a sparse index).
  global_secondary_indexes = try(values.global_secondary_indexes, [])

  ttl_enabled        = try(values.ttl_attribute, null) != null
  ttl_attribute_name = try(values.ttl_attribute, "")

  point_in_time_recovery_enabled = try(values.point_in_time_recovery, true) # 35-day restore window, ~$0.20/GB-month
  deletion_protection_enabled    = try(values.deletion_protection, true)
  # Encrypted at rest with the AWS owned key by default; set kms_key_arn for a customer managed key.
  server_side_encryption_enabled     = try(values.kms_key_arn, null) != null
  server_side_encryption_kms_key_arn = try(values.kms_key_arn, null)
}
