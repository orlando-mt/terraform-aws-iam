output "role_arns" {
  description = "Map of role keys to ARNs"
  value       = { for k, v in aws_iam_role.this : k => v.arn }
}

output "role_names" {
  description = "Map of role keys to names"
  value       = { for k, v in aws_iam_role.this : k => v.name }
}

output "role_unique_ids" {
  description = "Map of role keys to unique IDs"
  value       = { for k, v in aws_iam_role.this : k => v.unique_id }
}

output "custom_policy_arns" {
  description = "Map of custom policy keys to ARNs"
  value       = { for k, v in aws_iam_policy.custom : k => v.arn }
}

output "custom_policy_names" {
  description = "Map of custom policy keys to names"
  value       = { for k, v in aws_iam_policy.custom : k => v.name }
}

output "instance_profile_names" {
  description = "Map of role keys to instance profile names (roles with create_instance_profile)"
  value       = { for k, v in aws_iam_instance_profile.this : k => v.name }
}

output "instance_profile_arns" {
  description = "Map of role keys to instance profile ARNs"
  value       = { for k, v in aws_iam_instance_profile.this : k => v.arn }
}
