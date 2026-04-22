# RDS Database Module

## Overview
Tier 1 Primitive module that creates AWS RDS database instances with encryption, backups, and monitoring.

## Module Architecture
- **Tier**: Primitive (Tier 1)
- **AWS Resources Created**:
  - aws_db_instance

## Usage

```hcl
module "rds_postgres" {
  source = "../../modules/database/rds"

  identifier            = "acme-prod-postgres"
  engine                = "postgres"
  engine_version        = "14.7"
  instance_class        = "db.t3.medium"
  allocated_storage     = 100

  storage_encrypted     = true
  multi_az              = true
  backup_retention_days = 30

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  tags = {
    Environment = "prod"
    Application = "analytics"
  }
}
```

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| identifier | string | - | yes | Instance identifier |
| engine | string | - | yes | Database engine |
| engine_version | string | - | yes | Engine version |
| instance_class | string | - | yes | Instance class |
| allocated_storage | number | - | yes | Storage in GB |
| storage_encrypted | bool | true | no | Enable encryption |
| multi_az | bool | false | no | Enable Multi-AZ |
| backup_retention_days | number | 7 | no | Backup retention |
| db_subnet_group_name | string | - | yes | Subnet group name |
| vpc_security_group_ids | list(string) | [] | no | Security group IDs |
| publicly_accessible | bool | false | no | Public access |
| skip_final_snapshot | bool | false | no | Skip final snapshot |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| db_instance_id | string | Instance ID |
| db_instance_arn | string | Instance ARN |
| db_instance_endpoint | string | Instance endpoint |
| db_instance_address | string | Instance address |
| db_instance_port | string | Instance port |
| db_instance_engine | string | Database engine |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
- DB subnet group must exist
- Security group must be created
