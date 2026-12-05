# Registers (buys) a domain. Route 53 creates the public hosted zone for it and points the domain at that zone.
# Contact details come from a gitignored file in the live repo; WHOIS privacy hides them publicly.
resource "aws_route53domains_domain" "this" {
  domain_name       = var.domain_name
  duration_in_years = 1
  auto_renew        = true
  transfer_lock     = true

  admin_privacy      = true
  registrant_privacy = true
  tech_privacy       = true
  billing_privacy    = true

  dynamic "registrant_contact" {
    for_each = [var.contact]
    content {
      contact_type   = registrant_contact.value.contact_type
      first_name     = registrant_contact.value.first_name
      last_name      = registrant_contact.value.last_name
      email          = registrant_contact.value.email
      phone_number   = registrant_contact.value.phone_number
      address_line_1 = registrant_contact.value.address_line_1
      city           = registrant_contact.value.city
      state          = registrant_contact.value.state
      zip_code       = registrant_contact.value.zip_code
      country_code   = registrant_contact.value.country_code
    }
  }
  dynamic "admin_contact" {
    for_each = [var.contact]
    content {
      contact_type   = admin_contact.value.contact_type
      first_name     = admin_contact.value.first_name
      last_name      = admin_contact.value.last_name
      email          = admin_contact.value.email
      phone_number   = admin_contact.value.phone_number
      address_line_1 = admin_contact.value.address_line_1
      city           = admin_contact.value.city
      state          = admin_contact.value.state
      zip_code       = admin_contact.value.zip_code
      country_code   = admin_contact.value.country_code
    }
  }
  dynamic "tech_contact" {
    for_each = [var.contact]
    content {
      contact_type   = tech_contact.value.contact_type
      first_name     = tech_contact.value.first_name
      last_name      = tech_contact.value.last_name
      email          = tech_contact.value.email
      phone_number   = tech_contact.value.phone_number
      address_line_1 = tech_contact.value.address_line_1
      city           = tech_contact.value.city
      state          = tech_contact.value.state
      zip_code       = tech_contact.value.zip_code
      country_code   = tech_contact.value.country_code
    }
  }

  lifecycle {
    # A destroy would give up the domain. Remove it from state by hand if you really mean it.
    prevent_destroy = true
  }
}
