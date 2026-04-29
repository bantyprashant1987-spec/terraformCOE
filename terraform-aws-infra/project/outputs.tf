# VPC Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "VPC CIDR block"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"
  value       = module.vpc.nat_gateway_ids
}

# ALB Outputs
output "alb_arn" {
  description = "ALB ARN"
  value       = try(module.alb[0].alb_arn, null)
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = try(module.alb[0].alb_dns_name, null)
}

output "alb_zone_id" {
  description = "ALB Zone ID"
  value       = try(module.alb[0].alb_zone_id, null)
}

output "alb_security_group_id" {
  description = "ALB Security Group ID"
  value       = try(aws_security_group.alb[0].id, null)
}

# ============================================================================
# AIRFLOW OUTPUTS
# ============================================================================

output "airflow_instance_ids" {
  description = "IDs of Airflow EC2 instances"
  value       = try(aws_instance.airflow[*].id, [])
}

output "airflow_instance_ips" {
  description = "Private IP addresses of Airflow instances"
  value       = try(aws_instance.airflow[*].private_ip, [])
}

output "airflow_target_group_arn" {
  description = "ARN of Airflow target group (for adding more listeners/rules)"
  value       = try(aws_lb_target_group.airflow[0].arn, null)
}

output "airflow_access_url" {
  description = "URL to access Airflow through ALB"
  value       = try("http://${module.alb[0].alb_dns_name}:80", null)
}

output "airflow_security_group_id" {
  description = "Security group ID for Airflow instances"
  value       = try(aws_security_group.airflow[0].id, null)
}

# ============================================================================
# ARCHITECTURE REFERENCE
# ============================================================================

output "architecture_reference" {
  description = "Reference architecture diagram"
  value = <<-EOT

Internet Users
    ↓
 ALB (Public Subnets)
    ├─ Port 80 → Airflow Target Group
    ├─ Port 443 → Airflow Target Group (if HTTPS enabled)
    ↓
 Target Group (Airflow)
    ├─ Health checks: /health every 30 seconds
    ├─ Stickiness: Enabled (route user to same instance)
    ↓
 Airflow Instances (Private Subnets)
    ├─ Airflow 1: ${try(aws_instance.airflow[0].private_ip, "N/A")} (port ${var.airflow_port})
    ├─ Airflow 2: ${try(aws_instance.airflow[1].private_ip, "N/A")} (port ${var.airflow_port})
    └─ Security: Only reachable from ALB!

Access URLs:
  - HTTP: http://${try(module.alb[0].alb_dns_name, "N/A")}
  - HTTPS: https://${try(module.alb[0].alb_dns_name, "N/A")} (if certificate provided)

SSH Access (bastion required):
  ssh -i key.pem ec2-user@${try(aws_instance.airflow[0].private_ip, "N/A")}
EOT
}

# ============================================================================
# ENVIRONMENT INFO
# ============================================================================

# Environment Info
output "environment_info" {
  description = "Environment configuration summary"
  value = {
    project_name    = var.project_name
    environment     = var.environment
    region          = var.aws_region
    region_code     = local.region_code
    name_prefix     = local.name_prefix
    availability_zones = slice(data.aws_availability_zones.available.names, 0, length(local.public_cidrs))
    airflow_enabled = var.enable_airflow
    airflow_instances = var.enable_airflow ? var.airflow_instance_count : 0
  }
}

# ============================================================================
# REFERENCE FOR ADDING MORE INFRASTRUCTURE
# ============================================================================

# Reference for adding more infrastructure
output "deployment_guide" {
  description = "Guide for adding more resources"
  value = <<-EOT
To add more infrastructure to this environment:

FILE ORGANIZATION:
  ├── main.tf         → Entry point (minimal, read-only)
  ├── locals.tf       → Naming conventions
  ├── vpc.tf          → VPC and networking
  ├── alb.tf          → Load balancer
  ├── airflow.tf      → Airflow instances & ALB mapping
  ├── variables.tf    → Input variables
  ├── outputs.tf      → Output values
  ├── versions.tf     → Provider configuration
  └── dev.tfvars      → Development parameters

WORKFLOW:
  1. Modify dev.tfvars (change parameters)
  2. Preview: terraform plan -var-file="dev.tfvars"
  3. Deploy: terraform apply -var-file="dev.tfvars"

ADDING NEW SERVICES:
  1. Create new .tf file (e.g., rds.tf, cache.tf)
  2. Add variables to variables.tf
  3. Add parameters to dev.tfvars
  4. Run: terraform plan -var-file="dev.tfvars"

Example RDS Module (in rds.tf):
  module "rds_postgres" {
    source = "../../terraform-aws-modules/modules/database/rds"
    identifier = "${local.name_prefix}-postgres"
    engine = "postgres"
    engine_version = "14.7"
    instance_class = "db.t3.micro"
    allocated_storage = 20
    db_subnet_group_name = aws_db_subnet_group.this.name
    vpc_security_group_ids = [aws_security_group.rds.id]
  }

Example S3 Module (in storage.tf):
  module "s3_bucket" {
    source = "../../terraform-aws-modules/modules/storage/s3"
    bucket_name = "${local.name_prefix}-data"
    enable_versioning = true
    tags = var.common_tags
  }

NAMING CONVENTION:
  ${local.name_prefix} = "${var.project_name}-${var.environment}-${local.region_code}"
  Example: acme-dev-aps1-vpc, acme-dev-aps1-airflow-1

TAGS:
  All resources auto-tagged with: ${jsonencode(var.common_tags)}
EOT
}
