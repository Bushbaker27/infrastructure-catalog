# One user pool shared by several apps: each app gets its own client, so signing in to one app gives a
# managed-login session that the other apps reuse (single sign-on). Invite-only.

data "aws_region" "current" {}

resource "aws_cognito_user_pool" "this" {
  name                     = var.name
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]
  deletion_protection      = "ACTIVE"
  mfa_configuration        = var.mfa_configuration

  admin_create_user_config {
    allow_admin_create_user_only = true # invite-only, no public sign-up
  }

  software_token_mfa_configuration {
    enabled = true
  }

  password_policy {
    minimum_length                   = 12
    require_lowercase                = true
    require_uppercase                = true
    require_numbers                  = true
    require_symbols                  = false
    temporary_password_validity_days = 7
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  # Custom attributes can be added later but never changed or removed.
  dynamic "schema" {
    for_each = toset(var.custom_attributes)
    content {
      name                = schema.value
      attribute_data_type = "String"
      mutable             = true
      required            = false
      string_attribute_constraints {
        min_length = 1
        max_length = 256
      }
    }
  }
}

resource "aws_cognito_user_pool_client" "this" {
  for_each = var.clients

  name                                 = each.key
  user_pool_id                         = aws_cognito_user_pool.this.id
  generate_secret                      = false # browser apps: authorization code + PKCE
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = each.value.scopes
  supported_identity_providers         = ["COGNITO"]
  callback_urls                        = each.value.callback_urls
  logout_urls                          = each.value.callback_urls
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  prevent_user_existence_errors        = "ENABLED"
  enable_token_revocation              = true
  read_attributes                      = concat(["email", "email_verified"], [for a in var.custom_attributes : "custom:${a}"])
  write_attributes                     = ["email"] # custom attributes are set by admins only
  access_token_validity                = 60
  id_token_validity                    = 60
  refresh_token_validity               = each.value.refresh_token_days
  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }
}

# Login page: <domain_prefix>.auth.<region>.amazoncognito.com, or custom_domain (e.g. login.example.com).
locals {
  custom = var.custom_domain != null
  # Default zone: the parent of the login name (login.example.com -> example.com).
  zone_name = local.custom ? coalesce(var.custom_domain.zone_name, regex("^[^.]+\\.(.+)$", var.custom_domain.name)[0]) : null
}

data "aws_route53_zone" "this" {
  count = local.custom ? 1 : 0
  name  = local.zone_name
}

# Cognito custom domains are served by CloudFront, so the certificate must live in us-east-1.
module "certificate" {
  source  = "terraform-aws-modules/acm/aws"
  version = "6.3.1"

  create_certificate = local.custom
  region             = "us-east-1"
  domain_name        = try(var.custom_domain.name, "")
  zone_id            = try(data.aws_route53_zone.this[0].zone_id, "")
  validation_method  = "DNS"
}

resource "aws_cognito_user_group" "this" {
  for_each     = toset(var.groups)
  name         = each.key
  user_pool_id = aws_cognito_user_pool.this.id
}

resource "aws_cognito_user_pool_domain" "this" {
  domain                = local.custom ? var.custom_domain.name : var.domain_prefix
  certificate_arn       = local.custom ? module.certificate.acm_certificate_arn : null
  user_pool_id          = aws_cognito_user_pool.this.id
  managed_login_version = local.managed_login ? 2 : 1 # 1: classic hosted UI, which can't have a favicon or background

  depends_on = [aws_cognito_managed_login_branding.this] # version 2 needs every client to have a style first
}

locals {
  backgrounds   = { for k, f in { PAGE_BACKGROUND = var.background_file, FORM_BACKGROUND = var.form_background_file } : k => f if f != null }
  managed_login = var.favicon_svg != null || length(local.backgrounds) > 0
}

# Cognito's default look with our tab icon and backgrounds.
resource "aws_cognito_managed_login_branding" "this" {
  for_each = local.managed_login ? aws_cognito_user_pool_client.this : {}

  user_pool_id = aws_cognito_user_pool.this.id
  client_id    = each.value.id
  settings = jsonencode({ components = merge(
    var.favicon_svg == null ? {} : { favicon = { enabledTypes = ["SVG"] } }, # not Cognito's own .ico
    var.background_file == null ? {} : { pageBackground = { image = { enabled = true } } },
    var.form_background_file == null ? {} : { form = { backgroundImage = { enabled = true } } },
  ) })

  dynamic "asset" {
    for_each = var.favicon_svg == null ? [] : [1]
    content {
      category   = "FAVICON_SVG"
      color_mode = "DYNAMIC"
      extension  = "SVG"
      bytes      = base64encode(var.favicon_svg)
    }
  }

  dynamic "asset" {
    for_each = local.backgrounds
    content {
      category   = asset.key
      color_mode = "LIGHT" # the default style's only mode
      extension  = "SVG"
      bytes      = sensitive(filebase64(asset.value)) # not secret: keeps the whole image out of plan logs
    }
  }
}

resource "aws_route53_record" "login" {
  for_each = local.custom ? toset(["A", "AAAA"]) : toset([])
  zone_id  = data.aws_route53_zone.this[0].zone_id
  name     = var.custom_domain.name
  type     = each.value
  alias {
    name                   = aws_cognito_user_pool_domain.this.cloudfront_distribution
    zone_id                = aws_cognito_user_pool_domain.this.cloudfront_distribution_zone_id
    evaluate_target_health = false
  }
}

# Read-only directory access for apps in other accounts. The trust names the reader accounts and limits it to the
# listed role ARNs by condition, so a reader role doesn't have to exist first (IAM checks principal ARNs exist).
resource "aws_iam_role" "directory_reader" {
  count = length(var.directory_readers) > 0 ? 1 : 0
  name  = "${var.name}-directory-reader"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { AWS = distinct([for a in var.directory_readers : "arn:aws:iam::${split(":", a)[4]}:root"]) }
      Condition = { ArnEquals = { "aws:PrincipalArn" = var.directory_readers } }
    }]
  })
}

resource "aws_iam_role_policy" "directory_reader" {
  count = length(var.directory_readers) > 0 ? 1 : 0
  name  = "list-users"
  role  = aws_iam_role.directory_reader[0].id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "cognito-idp:ListUsers", Resource = aws_cognito_user_pool.this.arn }]
  })
}
