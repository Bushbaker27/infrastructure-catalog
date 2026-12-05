output "plan_role_arn" {
  description = "Role for pull request plans."
  value       = module.plan.arn
}

output "apply_role_arn" {
  description = "Role for applies from main."
  value       = module.apply.arn
}
