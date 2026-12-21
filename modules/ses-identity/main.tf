# A domain that can send through SES: Easy DKIM, a custom MAIL FROM (SPF passes on our own domain) and DMARC, all
# published in a Route 53 zone in this account. No terraform-aws-modules SES module exists.
data "aws_region" "current" {}

data "aws_route53_zone" "this" {
  name = coalesce(var.zone_name, var.domain) # default: the domain is its own zone's apex
}

locals {
  mail_from = "${var.mail_from_subdomain}.${var.domain}"
}

resource "aws_sesv2_email_identity" "this" {
  email_identity = var.domain # a domain identity gets Easy DKIM (RSA 2048) by default
}

# Easy DKIM always issues three tokens; count keeps the plan known before they exist.
resource "aws_route53_record" "dkim" {
  count   = 3
  zone_id = data.aws_route53_zone.this.zone_id
  name    = "${aws_sesv2_email_identity.this.dkim_signing_attributes[0].tokens[count.index]}._domainkey.${var.domain}"
  type    = "CNAME"
  ttl     = 1800
  records = ["${aws_sesv2_email_identity.this.dkim_signing_attributes[0].tokens[count.index]}.dkim.amazonses.com"]
}

resource "aws_sesv2_email_identity_mail_from_attributes" "this" {
  email_identity         = aws_sesv2_email_identity.this.email_identity
  mail_from_domain       = local.mail_from
  behavior_on_mx_failure = "USE_DEFAULT_VALUE"
}

resource "aws_route53_record" "mail_from_mx" {
  zone_id = data.aws_route53_zone.this.zone_id
  name    = local.mail_from
  type    = "MX"
  ttl     = 1800
  records = ["10 feedback-smtp.${data.aws_region.current.region}.amazonses.com"]
}

resource "aws_route53_record" "mail_from_spf" {
  zone_id = data.aws_route53_zone.this.zone_id
  name    = local.mail_from
  type    = "TXT"
  ttl     = 1800
  records = ["v=spf1 include:amazonses.com ~all"]
}

resource "aws_route53_record" "dmarc" {
  zone_id = data.aws_route53_zone.this.zone_id
  name    = "_dmarc.${var.domain}"
  type    = "TXT"
  ttl     = 1800
  records = ["v=DMARC1; p=${var.dmarc_policy}"]
}
