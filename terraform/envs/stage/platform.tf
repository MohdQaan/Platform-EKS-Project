module "platform" {
  source = "../../modules/platform"

  name = "stage"

  vpc_cidr        = "10.1.0.0/16"
  azs             = ["us-east-1a", "us-east-1b"]
  private_subnets = ["10.1.0.0/20", "10.1.16.0/20"]
  public_subnets  = ["10.1.200.0/24", "10.1.201.0/24"]

  admin_principal_arns = var.admin_principal_arns
}
