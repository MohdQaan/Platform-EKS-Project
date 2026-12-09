output "plan_role_arn" {
  value = aws_iam_role.github_plan.arn
}

output "apply_role_arns" {
  value = { for env, role in aws_iam_role.apply : env => role.arn }
}
