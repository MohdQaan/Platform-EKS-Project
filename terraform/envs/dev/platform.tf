module "platform" {
  source = "../../modules/platform"

  name = "dev"

  vpc_cidr        = "10.0.0.0/16"
  azs             = ["us-east-1a", "us-east-1b"]
  private_subnets = ["10.0.0.0/20", "10.0.16.0/20"]
  public_subnets  = ["10.0.200.0/24", "10.0.201.0/24"]

  admin_principal_arns = var.admin_principal_arns
}
