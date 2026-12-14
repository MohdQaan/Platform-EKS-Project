resource "aws_db_subnet_group" "app" {
  name       = "${var.name}-shopnest"
  subnet_ids = module.vpc.private_subnets
}

# No egress rules on purpose: the database never needs to call out.
resource "aws_security_group" "db" {
  name        = "${var.name}-shopnest-db"
  description = "Postgres, reachable from the EKS nodes only"
  vpc_id      = module.vpc.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "db_from_nodes" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = module.eks.node_security_group_id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
  description                  = "Postgres from EKS worker nodes"
}

resource "aws_db_instance" "app" {
  #checkov:skip=CKV_AWS_157:Multi-AZ is set per environment (prod enables it). Single-AZ keeps dev cheap and Free-plan eligible.
  #checkov:skip=CKV_AWS_118:Enhanced monitoring adds a role and cost. CloudWatch log exports are enabled instead.
  #checkov:skip=CKV_AWS_293:Deletion protection is set per environment (prod enables it) so dev can be destroyed after each session.
  #checkov:skip=CKV_AWS_353:Performance Insights is not needed for this workload.
  #checkov:skip=CKV2_AWS_30:Query logging needs a custom parameter group. Postgres logs are exported to CloudWatch.

  identifier     = "${var.name}-shopnest-db"
  engine         = "postgres"
  engine_version = var.db_engine_version
  instance_class = var.db_instance_class

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "shopnest"
  username = "shopnest_admin"
  # RDS creates the password and keeps it in Secrets Manager.
  # It never appears in Terraform state, git or logs.
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.app.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = var.db_multi_az

  backup_retention_period             = var.db_backup_retention_days
  deletion_protection                 = var.db_deletion_protection
  skip_final_snapshot                 = !var.db_deletion_protection
  final_snapshot_identifier           = var.db_deletion_protection ? "${var.name}-shopnest-final" : null
  copy_tags_to_snapshot               = true
  auto_minor_version_upgrade          = true
  iam_database_authentication_enabled = true
  enabled_cloudwatch_logs_exports     = ["postgresql", "upgrade"]
  apply_immediately                   = true
}

# Non-sensitive connection details, in a secret with a fixed name so git can reference it.
resource "aws_secretsmanager_secret" "db_connection" {
  #checkov:skip=CKV_AWS_149:Holds only host, port, database and user, no password. The default AWS-managed key is enough.
  #checkov:skip=CKV2_AWS_57:There is no credential in this secret to rotate.

  name                    = "shopnest/${var.name}/db-connection"
  recovery_window_in_days = 0 # lets us destroy and rebuild the environment without name-reuse errors
}

resource "aws_secretsmanager_secret_version" "db_connection" {
  secret_id = aws_secretsmanager_secret.db_connection.id
  secret_string = jsonencode({
    DB_HOST = aws_db_instance.app.address
    DB_PORT = tostring(aws_db_instance.app.port)
    DB_NAME = aws_db_instance.app.db_name
    DB_USER = aws_db_instance.app.username
  })
}
