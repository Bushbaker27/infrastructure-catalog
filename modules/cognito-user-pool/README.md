# cognito-user-pool

Invite-only Cognito user pool shared by several browser apps (authorization code + PKCE, no client secrets).
Each entry in `clients` is one app; users signed in to one app are signed in to the others through the
shared login page session.

Optional `custom_domain` puts the login page on your own name: a us-east-1 ACM certificate (DNS-validated in
`zone_name`, default: the parent of the name) plus A/AAAA aliases. Cognito requires the parent of that name to
resolve, so the zone's owner must give a bare apex a record first (v1's `create_parent_record` moved out of this
module: two pools in one zone both tried to create it).

`deletion_protection` is on. Schema (custom attributes) can only grow.

Optional `groups` creates user groups (free). Members' tokens carry the names in `cognito:groups`, which an app's
API can check (an admin view, say). Membership stays outside Terraform:
`aws cognito-idp admin-add-user-to-group --user-pool-id <id> --username <sub> --group-name <group>`.

Optional `directory_readers` (IAM role ARNs, any account) creates `<name>-directory-reader`, which those roles may
assume to call `cognito-idp:ListUsers` on this pool and nothing else, so an app's admin view can show names and
emails instead of subs. Output: `directory_reader_role_arn`. The readers still need `sts:AssumeRole` on it themselves.

Optional `favicon_svg` (the text of a square SVG) gives the login page a tab icon. The classic hosted UI can't have
one, so this also moves the page to managed login: Cognito's newer default look, for every client of the pool. It
needs the Essentials (the default for new pools) or Plus plan. Keep the SVG plain: Cognito rejects some attributes,
such as `role` and `aria-*`.

Optional `background_file` (absolute path of an SVG under 1 MB) replaces the managed login page's background and also
turns managed login on. CSS animation works; `<image>`, `<use>`, `<animate>` and `xlink` are rejected.

Optional `form_background_file` does the same for the sign-in form. On phones Cognito stretches the form over the whole
screen, hiding the page background, so this is what shows there. Keep it plain behind the fields.
