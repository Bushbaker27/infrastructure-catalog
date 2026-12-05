# org-account unit

Wraps [`modules/org-account`](../../modules/org-account). Apply from the management account.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Account name. |
| `email` | yes | Unique root email. Keep it out of public repos. |
| `sso_user_name` | yes | Identity Center user to grant access. |
| `parent_id` | no | OU id; default org root. |
| `sso_permission_set_name` | no | Default `AdministratorAccess`. |
| `sso_group_name` | no | Group to also assign, e.g. `Administrators`. |

```hcl
unit "account_example" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/org-account?ref=units/org-account/v1.0.0"
  path   = "accounts/example"
  values = { name = "example", email = local.accounts.example.email, sso_user_name = local.accounts.sso_user_name }
}
```
