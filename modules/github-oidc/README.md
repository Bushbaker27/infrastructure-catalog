# github-oidc

GitHub Actions OIDC provider plus two roles in one account:

| Role | Who can assume it | Access |
|---|---|---|
| `github-plan` | pull requests in `repositories` | `ReadOnlyAccess`, minus reads of app data (S3 objects outside the state bucket, DynamoDB items, logs, KMS decrypt except the `aws/lambda` key used through Lambda, so `terragrunt plan` sees Lambda environment variables, secrets, Cognito users) |
| `github-apply` | pushes to `main` in `repositories` | `apply_policy_arns` (default `AdministratorAccess`) |

The trust uses exact `sub` matches (`repo:<owner>/<name>:pull_request`, `repo:<owner>/<name>:ref:refs/heads/main`).
Repos with GitHub's immutable subjects (`use_immutable_subject: true`) send `repo:<owner>@<id>/<name>@<id>:...`;
list them in that form. Check with `gh api repos/<owner>/<name>/actions/oidc/customization/sub`. The ID form also
survives renames and can't be claimed by someone re-creating a deleted repo name.
Jobs must not set `environment:`, which changes the `sub` claim. Forked PRs get no OIDC token.

The first apply has to come from an admin on your machine: CI can't create the role it runs as.
