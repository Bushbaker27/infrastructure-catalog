# github-oidc unit

```hcl
unit "github_oidc" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/github-oidc?ref=units/github-oidc/v1.0.0"
  path   = "github-oidc"
  values = { repositories = ["Bushbaker27/ephermed"] }
}
```

Expects `root.hcl` to name the state bucket `<account>-<region>-terraform-state`.
