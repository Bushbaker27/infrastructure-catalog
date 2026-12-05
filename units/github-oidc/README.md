# github-oidc unit

```hcl
unit "github_oidc" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/github-oidc?ref=units/github-oidc/v1.0.0"
  path   = "github-oidc"
  values = { repositories = ["Bushbaker27@71279551/ephermed@1059774761"] } # as in the token sub claim
}
```

Expects `root.hcl` to name the state bucket `<account>-<region>-terraform-state`.
