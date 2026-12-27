# cognito-user-pool unit

```hcl
unit "personal_pool" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/cognito-user-pool?ref=units/cognito-user-pool/v2.4.0"
  path   = "pools/personal"
  values = {
    name          = "personal"
    custom_domain = { name = "login.example.com" } # example.com must already resolve
    after         = ["../../records/example.com"] # the unit that gives the apex a record
    clients = {
      photos = { callback_urls = ["https://photos.example.com/", "http://localhost:5173/"], refresh_token_days = 7 } # days optional, default 30
    }
    groups = ["photos-admins"] # optional; tokens of members carry cognito:groups
    directory_readers = ["arn:aws:iam::111111111111:role/photos-api"] # optional; may assume <name>-directory-reader
    favicon_svg = file("${get_terragrunt_dir()}/login-favicon.svg") # optional; also switches the page to managed login
    background_file = "${get_terragrunt_dir()}/login-background.svg" # optional; same
    form_background_file = "${get_terragrunt_dir()}/login-form-background.svg" # optional; same, and shows on phones
  }
}
```

Apps in other accounts take `issuer` and `client_ids["<app>"]` as plain values (they are public identifiers).
