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

output "nat_gateway_ips" {
  description = "NAT Gateway public IPs"
  value       = module.vpc.nat_gateway_ips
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
  }
}

# Reference for adding more infrastructure
output "deployment_guide" {
  description = "Guide for adding more resources"
  value = <<-EOT
To add more infrastructure to this environment:

1. Add module blocks in main.tf
2. Reference the modules from terraform-aws-modules/
3. Use local.name_prefix for consistent naming: "${local.name_prefix}"
4. Use var.common_tags for consistent tagging
5. Run: terraform plan -var-file=tfvars/${var.environment}-${local.region_code}.tfvars
6. Deploy: terraform apply -var-file=tfvars/${var.environment}-${local.region_code}.tfvars

Example RDS Module:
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

Example S3 Module:
  module "s3_bucket" {
    source = "../../terraform-aws-modules/modules/storage/s3"
    bucket_name = "${local.name_prefix}-data"
    enable_versioning = true
    tags = var.common_tags
  }
EOT
}
