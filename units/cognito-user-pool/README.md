# cognito-user-pool unit

```hcl
unit "personal_pool" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/cognito-user-pool?ref=units/cognito-user-pool/v2.1.0"
  path   = "pools/personal"
  values = {
    name          = "personal"
    custom_domain = { name = "login.example.com" } # example.com must already resolve
    after         = ["../../records/example.com"] # the unit that gives the apex a record
    clients = {
      photos = { callback_urls = ["https://photos.example.com/", "http://localhost:5173/"] }
    }
    groups = ["photos-admins"] # optional; tokens of members carry cognito:groups
  }
}
```

Apps in other accounts take `issuer` and `client_ids["<app>"]` as plain values (they are public identifiers).
