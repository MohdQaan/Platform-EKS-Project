module "platform" {
  source = "../../modules/platform"

  name = "prod"

  vpc_cidr        = "10.2.0.0/16"
  azs             = ["us-east-1a", "us-east-1b"]
  private_subnets = ["10.2.0.0/20", "10.2.16.0/20"]
  public_subnets  = ["10.2.200.0/24", "10.2.201.0/24"]

  node_min_size     = 2
  node_max_size     = 5
  node_desired_size = 3

  admin_principal_arns = var.admin_principal_arns

  db_multi_az              = true
  db_deletion_protection   = true
  db_backup_retention_days = 7
}
