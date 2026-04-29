# ============================================================================
# LOCALS - Naming Conventions & Configuration
# ============================================================================
# This file defines reusable local values used throughout the configuration
# Modify here to change naming patterns or add new calculations

locals {
  # Region short code mapping (e.g., ap-south-1 → aps1)
  region_code = var.region_short_code != "" ? var.region_short_code : lookup(
    var.region_code_map,
    var.aws_region,
    substr(var.aws_region, 0, 4)
  )
  
  # Standard naming convention: {project}-{environment}-{region_code}-{service}
  # Example: acme-dev-aps1-vpc, acme-prod-use1-alb
  name_prefix = "${var.project_name}-${var.environment}-${local.region_code}"
  
  # Network CIDR blocks
  vpc_cidr      = var.vpc_cidr_block
  public_cidrs  = var.public_subnet_cidrs
  private_cidrs = var.private_subnet_cidrs
}

# Get available Availability Zones in the region
data "aws_availability_zones" "available" {
  state = "available"
}
