output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnets
}

output "public_subnet_ids" {
  value = module.vpc.public_subnets
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "db_endpoint" {
  value = aws_db_instance.app.address
}

output "db_master_secret_arn" {
  description = "Secrets Manager secret that RDS manages for the master password"
  value       = one(aws_db_instance.app.master_user_secret).secret_arn
}
