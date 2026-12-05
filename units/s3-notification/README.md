# s3-notification unit

Invokes a `lambda-function` unit on S3 events from an `s3-bucket` unit, using the
[s3-bucket notification submodule](https://registry.terraform.io/modules/terraform-aws-modules/s3-bucket/aws/5.18.0/submodules/notification),
which also creates the bucket-scoped `lambda:InvokeFunction` permission.

```hcl
unit "uploaded" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/s3-notification?ref=units/s3-notification/v1.0.0"
  path   = "uploaded"
  values = {
    bucket_path   = "../bucket"
    function_path = "../processor"
    filter_prefix = "transfers/"
  }
}
```
