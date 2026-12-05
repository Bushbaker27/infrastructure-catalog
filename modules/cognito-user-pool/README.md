# cognito-user-pool

Invite-only Cognito user pool shared by several browser apps (authorization code + PKCE, no client secrets).
Each entry in `clients` is one app; users signed in to one app are signed in to the others through the
shared login page session.

Optional `custom_domain` puts the login page on your own name: a us-east-1 ACM certificate (DNS-validated in
`zone_name`) plus A/AAAA aliases. Cognito requires the parent of that name to resolve; set
`create_parent_record = true` when the parent is a bare apex with no record yet.

`deletion_protection` is on. Schema (custom attributes) can only grow.
