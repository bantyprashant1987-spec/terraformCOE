# VPC Module

## Overview
Tier 2 Composite module that creates a complete VPC infrastructure with public/private subnets, Internet Gateway, NAT Gateways, and route tables.

## Module Architecture
- **Tier**: Composite (Tier 2)
- **Dependencies**: None (combines primitives)
- **AWS Resources Created**:
  - `aws_vpc` - Virtual Private Cloud
  - `aws_subnet` - Public and Private subnets
  - `aws_internet_gateway` - Internet Gateway
  - `aws_nat_gateway` - NAT Gateways for private subnets
  - `aws_route_table` - Route tables
  - `aws_route_table_association` - Route table associations

## Usage

```hcl
module "vpc" {
  source = "../../modules/networking/vpc"

  name               = "acme-prod-aps1-core-vpc"
  cidr_block         = "10.0.0.0/16"
  enable_nat_gateway = true

  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
  availability_zones   = ["ap-south-1a", "ap-south-1b"]

  tags = {
    Environment = "prod"
    Project     = "core"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| cidr_block | string | - | yes | CIDR block for the VPC |
| name | string | - | yes | Name tag for the VPC |
| enable_dns_hostnames | bool | true | no | Enable DNS hostnames in the VPC |
| enable_dns_support | bool | true | no | Enable DNS support in the VPC |
| enable_nat_gateway | bool | true | no | Enable NAT Gateway for private subnets |
| public_subnet_cidrs | list(string) | [] | no | CIDR blocks for public subnets |
| private_subnet_cidrs | list(string) | [] | no | CIDR blocks for private subnets |
| availability_zones | list(string) | [] | no | Availability zones for subnets |
| tags | map(string) | {} | no | Tags to apply to all resources |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| vpc_id | string | ID of the VPC |
| vpc_arn | string | ARN of the VPC |
| vpc_cidr_block | string | CIDR block of the VPC |
| public_subnet_ids | list(string) | IDs of public subnets |
| private_subnet_ids | list(string) | IDs of private subnets |
| nat_gateway_ids | list(string) | IDs of NAT Gateways |
| internet_gateway_id | string | ID of the Internet Gateway |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
- Valid CIDR blocks
- Valid Availability Zones for target region

## Notes

- Follows enterprise naming convention: `{company}-{env}-{region}-{service}-{resource_type}`
- NAT Gateways created only if `enable_nat_gateway = true`
- Subnets must be passed in same order as availability zones for proper distribution
