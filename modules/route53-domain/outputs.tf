output "zone_id" {
  description = "Hosted zone Route 53 created for the domain."
  value       = aws_route53domains_domain.this.hosted_zone_id
}

output "name_servers" {
  description = "Name servers the domain points at."
  value       = [for ns in aws_route53domains_domain.this.name_server : ns.name]
}
