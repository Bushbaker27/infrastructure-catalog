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
  refresh_token_validity               = 30
  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }
}

# Login page: <domain_prefix>.auth.<region>.amazoncognito.com, or custom_domain (e.g. login.example.com).
locals {
  custom = var.custom_domain != null
}

data "aws_route53_zone" "this" {
  count = local.custom ? 1 : 0
  name  = var.custom_domain.zone_name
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

# Cognito refuses a custom domain whose parent name has no A record. Optional placeholder for a bare apex.
resource "aws_route53_record" "parent" {
  count   = try(var.custom_domain.create_parent_record, false) ? 1 : 0
  zone_id = data.aws_route53_zone.this[0].zone_id
  name    = regex("^[^.]+\\.(.+)$", var.custom_domain.name)[0]
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"] # shortcut: TEST-NET placeholder (RFC 5737), replace with a real site when the apex gets one
}

resource "aws_cognito_user_pool_domain" "this" {
  domain                = local.custom ? var.custom_domain.name : var.domain_prefix
  certificate_arn       = local.custom ? module.certificate.acm_certificate_arn : null
  user_pool_id          = aws_cognito_user_pool.this.id
  managed_login_version = 1 # classic hosted UI; version 2 needs a branding resource

  depends_on = [aws_route53_record.parent]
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
