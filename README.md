# infrastructure-catalog

Versioned Terraform modules and Terragrunt units/stacks. Each app repo keeps its own `infrastructure-live/`
and pulls units from here by tag. Nothing here holds state.

```
modules/   # Terraform logic. All config comes in as variables.
units/     # Terragrunt wrappers: wire values/dependencies into a module.
stacks/    # Compositions of units.
```

## Standards

- Prefer [terraform-aws-modules](https://registry.terraform.io/namespaces/terraform-aws-modules). If a unit only maps
  values to one community module's inputs, point the unit straight at it (`tfr:///terraform-aws-modules/<name>/aws?version=x.y.z`)
  and write no module.
- Write a module only to compose several modules/resources (e.g. `static-site`), or when no community module exists
  (`org-account`, `cognito-spa-auth`).
- Pin community module versions exactly.

## Versioning

Every component has a `version.txt` (`vMAJOR.MINOR.PATCH`). A PR that changes a component must bump it.
`.github/workflows/semver_tagging.yml` checks this on the PR, then tags on merge (only it and the owner can create
tags, and only the owner can merge):

- `units/dummy/v1.2.0`: exact, what live repos pin
- `units/dummy/v1`: floating major, moved on every release

Units load their module by repo-relative path with `update_source_with_cas = true`, so the module always comes
from the same commit as the unit. Bump the unit whenever its module changes. Needs Terragrunt >= 1.1.4.

## Consuming

```hcl
# <app-repo>/infrastructure-live/<account>/<region>/terragrunt.stack.hcl
unit "dummy" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/dummy?ref=units/dummy/v1.0.0"
  path   = "dummy"
  values = { text = "hello" }
}
```

The consuming repo provides `root.hcl` (provider, backend, `common_tags`), `environment.hcl` and `region.hcl`.
See [aws-root](https://github.com/Bushbaker27/aws-root).
