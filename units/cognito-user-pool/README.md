# cognito-user-pool unit

```hcl
unit "personal_pool" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/cognito-user-pool?ref=units/cognito-user-pool/v1.0.0"
  path   = "pools/personal"
  values = {
    name          = "personal"
    custom_domain = { name = "login.example.com", zone_name = "example.com", create_parent_record = true }
    clients = {
      photos = { callback_urls = ["https://photos.example.com/", "http://localhost:5173/"] }
    }
  }
}
```

Apps in other accounts take `issuer` and `client_ids["<app>"]` as plain values (they are public identifiers).
