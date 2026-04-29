# ============================================================================
# VPC - Virtual Private Cloud Network Configuration
# ============================================================================
# Creates the main VPC with public and private subnets
# 
# USAGE:
#   - Edit dev.tfvars to change VPC CIDR: vpc_cidr_block = "10.0.0.0/16"
#   - Edit dev.tfvars to change subnets: public_subnet_cidrs, private_subnet_cidrs
#   - Edit dev.tfvars to enable NAT: enable_nat_gateway = true/false

module "vpc" {
  source = "../../terraform-aws-modules/modules/networking/vpc"

  # Network configuration (from dev.tfvars)
  cidr_block             = local.vpc_cidr
  public_subnet_cidrs    = local.public_cidrs
  private_subnet_cidrs   = local.private_cidrs
  availability_zones     = slice(data.aws_availability_zones.available.names, 0, length(local.public_cidrs))
  enable_nat_gateway     = var.enable_nat_gateway
  
  # Naming
  name = "${local.name_prefix}-vpc"
  
  # Tags applied to all VPC resources
  tags = merge(
    var.common_tags,
    {
      Name        = "${local.name_prefix}-vpc"
      Environment = var.environment
    }
  )
}

# ============================================================================
# OUTPUT: VPC Details
# ============================================================================
# Use these to reference VPC in other resources
# Example: module.vpc.vpc_id, module.vpc.public_subnet_ids, etc.
