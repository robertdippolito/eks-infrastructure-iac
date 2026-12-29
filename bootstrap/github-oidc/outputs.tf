output "role_arns" {
  description = "Role ARNs to store as GitHub secrets."
  value       = { for name, role in aws_iam_role.github : name => role.arn }
}
