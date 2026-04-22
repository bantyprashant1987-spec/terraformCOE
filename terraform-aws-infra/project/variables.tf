variable "project_name" {
  description = "Project/Company name for naming convention"
  type        = string
  validation {
    condition     = length(var.project_name) <= 10
    error_message = "Project name must be 10 characters or less (AWS naming constraints)"
  }
}

variable "environment" {
  description = "Environment name (dev, stg, prod, dr, etc.)"
  type        = string
  validation {
    condition     = contains(["dev", "stg", "staging", "prod", "production", "dr", "test"], var.environment)
    error_message = "Environment must be one of: dev, stg, staging, prod, production, dr, test"
  }
}

variable "aws_region" {
  description = "AWS region (ap-south-1, us-east-1, eu-west-1, etc.)"
  type        = string
  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]$", var.aws_region))
    error_message = "Region must be valid AWS region format (e.g., ap-south-1)"
  }
}

variable "region_short_code" {
  description = "Short code for region (aps1, use1, euw1, etc.)"
  type        = string
  default     = ""
  # If empty, will be auto-generated from aws_region
}

variable "vpc_cidr_block" {
  description = "CIDR block for VPC"
  type        = string
  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "VPC CIDR block must be valid CIDR notation (e.g., 10.0.0.0/16)"
  }
}

variable "public_subnet_cidrs" {
  description = "List of public subnet CIDR blocks"
  type        = list(string)
  validation {
    condition     = length(var.public_subnet_cidrs) >= 2
    error_message = "Minimum 2 public subnets required for HA"
  }
}

variable "private_subnet_cidrs" {
  description = "List of private subnet CIDR blocks"
  type        = list(string)
  validation {
    condition     = length(var.private_subnet_cidrs) >= 2
    error_message = "Minimum 2 private subnets required for HA"
  }
}

variable "enable_alb" {
  description = "Enable Application Load Balancer"
  type        = bool
  default     = true
}

variable "alb_internal" {
  description = "Is ALB internal (true) or internet-facing (false)"
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnet internet access"
  type        = bool
  default     = true
}

variable "enable_vpn_gateway" {
  description = "Enable VPN Gateway for site-to-site VPN"
  type        = bool
  default     = false
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs"
  type        = bool
  default     = false
}

variable "acm_certificate_arn" {
  description = "ARN of ACM certificate for HTTPS listener (optional, if not provided HTTPS listener will have fixed response)"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    CostCenter = "Engineering"
    Owner      = "Infrastructure"
  }
}

variable "cidr_map" {
  description = "CIDR configuration per environment"
  type = map(object({
    vpc_cidr             = string
    public_subnets      = list(string)
    private_subnets    = list(string)
  }))
  default = {
    dev = {
      vpc_cidr      = "10.0.0.0/16"
      public_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
      private_subnets = ["10.0.10.0/24", "10.0.11.0/24"]
    }
    stg = {
      vpc_cidr      = "10.1.0.0/16"
      public_subnets = ["10.1.1.0/24", "10.1.2.0/24"]
      private_subnets = ["10.1.10.0/24", "10.1.11.0/24"]
    }
    prod = {
      vpc_cidr      = "10.2.0.0/16"
      public_subnets = ["10.2.1.0/24", "10.2.2.0/24"]
      private_subnets = ["10.2.10.0/24", "10.2.11.0/24"]
    }
    dr = {
      vpc_cidr      = "10.3.0.0/16"
      public_subnets = ["10.3.1.0/24", "10.3.2.0/24"]
      private_subnets = ["10.3.10.0/24", "10.3.11.0/24"]
    }
  }
}

variable "region_code_map" {
  description = "Short codes for AWS regions"
  type        = map(string)
  default = {
    "ap-south-1"    = "aps1"
    "us-east-1"     = "use1"
    "us-west-2"     = "usw2"
    "eu-west-1"     = "euw1"
    "eu-central-1"  = "euc1"
    "ap-southeast-1" = "apse1"
    "ap-northeast-1" = "apne1"
  }
}
