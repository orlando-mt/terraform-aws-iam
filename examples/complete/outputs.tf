output "role_arns" {
  description = "ARNs of the created roles"
  value       = module.iam.role_arns
}

output "instance_profile_names" {
  description = "Instance profiles created"
  value       = module.iam.instance_profile_names
}
