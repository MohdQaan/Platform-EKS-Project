output "plan_role_arn" {
  value = aws_iam_role.github_plan.arn
}

output "apply_role_arns" {
  value = { for env, role in aws_iam_role.apply : env => role.arn }
}

output "ecr_push_role_arn" {
  value = aws_iam_role.ecr_push.arn
}
