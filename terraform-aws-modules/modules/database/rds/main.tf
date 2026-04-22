resource "aws_db_instance" "this" {
  identifier     = var.identifier
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage    = var.allocated_storage
  storage_encrypted    = var.storage_encrypted
  multi_az             = var.multi_az
  backup_retention_period = var.backup_retention_days

  db_subnet_group_name            = var.db_subnet_group_name
  vpc_security_group_ids          = var.vpc_security_group_ids
  publicly_accessible             = var.publicly_accessible
  skip_final_snapshot             = var.skip_final_snapshot
  final_snapshot_identifier       = !var.skip_final_snapshot ? "${var.identifier}-final-snapshot" : null

  enable_cloudwatch_logs_exports = [
    var.engine == "postgres" ? "postgresql" : var.engine == "mysql" ? "error" : "audit"
  ]

  tags = merge(
    var.tags,
    { Name = var.identifier }
  )

  lifecycle {
    ignore_changes = [password]
  }
}
