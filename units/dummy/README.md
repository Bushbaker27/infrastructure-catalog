# dummy unit

Wraps [`modules/dummy`](../../modules/dummy). Needs a `root.hcl` in the consuming repo (provider, backend, tags).

| Value | Type | Description |
|-------|------|-------------|
| `text` | `string` | Passed to the module. |

```hcl
unit "dummy" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/dummy?ref=units/dummy/v1.0.0"
  path   = "dummy"
  values = { text = "hello" }
}
```
