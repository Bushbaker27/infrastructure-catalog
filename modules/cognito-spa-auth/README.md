# cognito-spa-auth

Cognito user pool for a single-page app: invite-only (admins create users), email as username, optional TOTP MFA,
hosted UI, and a public app client using the authorization code flow with PKCE. Deletion protection is on.

| Input | Type | Description |
|-------|------|-------------|
| `name` | `string` | Pool and client name. |
| `domain_prefix` | `string` | Hosted UI prefix. |
| `callback_urls` | `list(string)` | Sign-in/sign-out redirect URLs. |

| Output | Description |
|--------|-------------|
| `user_pool_id` | Pool id. |
| `client_id` | Client id / JWT audience. |
| `issuer` | OIDC issuer URL. |
| `domain_url` | Hosted UI base URL. |

Add a user: `aws cognito-idp admin-create-user --user-pool-id <id> --username <email>`
(Cognito emails a temporary password).
