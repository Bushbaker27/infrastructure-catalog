# route53-domain

Registers a domain with Route 53 Domains (billed yearly; auto-renew on, transfer lock on, WHOIS privacy on).
Route 53 creates the public hosted zone during registration; add records to it with the `route53-zone` unit
(`create_zone = false`). `prevent_destroy` stops Terraform from releasing the domain.
