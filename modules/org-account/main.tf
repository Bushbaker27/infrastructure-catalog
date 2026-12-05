resource "aws_organizations_account" "this" {
  name              = var.name
  email             = var.email
  parent_id         = var.parent_id
  close_on_deletion = false
  role_name         = "OrganizationAccountAccessRole" # created by Organizations in the new account

  lifecycle {
    # Closing an account is a 90-day, mostly irreversible process. Remove from state by hand if you really mean it.
    prevent_destroy = true
    # AWS does not return these after creation; changing them would force a new account.
    ignore_changes = [role_name, iam_user_access_to_billing]
  }
}

data "aws_ssoadmin_instances" "this" {}

data "aws_ssoadmin_permission_set" "this" {
  instance_arn = one(data.aws_ssoadmin_instances.this.arns)
  name         = var.sso_permission_set_name
}

data "aws_identitystore_user" "this" {
  identity_store_id = one(data.aws_ssoadmin_instances.this.identity_store_ids)
  alternate_identifier {
    unique_attribute {
      attribute_path  = "UserName"
      attribute_value = var.sso_user_name
    }
  }
}

resource "aws_ssoadmin_account_assignment" "this" {
  instance_arn       = one(data.aws_ssoadmin_instances.this.arns)
  permission_set_arn = data.aws_ssoadmin_permission_set.this.arn
  principal_type     = "USER"
  principal_id       = data.aws_identitystore_user.this.user_id
  target_type        = "AWS_ACCOUNT"
  target_id          = aws_organizations_account.this.id
}

# Optional: also grant a group (e.g. "Administrators"), so membership, not per-account edits, controls who gets in.
data "aws_identitystore_group" "this" {
  count             = var.sso_group_name == null ? 0 : 1
  identity_store_id = one(data.aws_ssoadmin_instances.this.identity_store_ids)
  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = var.sso_group_name
    }
  }
}

resource "aws_ssoadmin_account_assignment" "group" {
  count              = var.sso_group_name == null ? 0 : 1
  instance_arn       = one(data.aws_ssoadmin_instances.this.arns)
  permission_set_arn = data.aws_ssoadmin_permission_set.this.arn
  principal_type     = "GROUP"
  principal_id       = data.aws_identitystore_group.this[0].group_id
  target_type        = "AWS_ACCOUNT"
  target_id          = aws_organizations_account.this.id
}
