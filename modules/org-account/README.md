# org-account

Creates a member account in the AWS Organization and assigns an IAM Identity Center user a permission set in it,
so `aws sso login` works for the new account right away. Apply from the management account.

The account has `prevent_destroy`: Terraform will refuse to close it.

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `name` | `string` | | Account name. |
| `email` | `string` | | Unique root email you can read. |
| `parent_id` | `string` | `null` (org root) | Root or OU id. |
| `sso_user_name` | `string` | | Identity Center user name. |
| `sso_permission_set_name` | `string` | `AdministratorAccess` | Permission set to assign. |

| Output | Description |
|--------|-------------|
| `account_id` | New account id. |
| `access_role_arn` | `OrganizationAccountAccessRole` ARN in the new account. |
