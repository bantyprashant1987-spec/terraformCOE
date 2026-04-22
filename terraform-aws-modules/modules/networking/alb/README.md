# Application Load Balancer Module

## Overview
Tier 2 Composite module that creates an AWS Application Load Balancer with optional access logging and security configurations.

## Module Architecture
- **Tier**: Composite (Tier 2)
- **Dependencies**: None (primitive module)
- **AWS Resources Created**:
  - `aws_lb` - Application Load Balancer

## Usage

```hcl
module "alb" {
  source = "../../modules/networking/alb"

  name               = "acme-prod-aps1-core-alb"
  internal           = false
  load_balancer_type = "application"
  subnets            = ["subnet-12345", "subnet-67890"]
  security_groups    = ["sg-12345"]

  enable_deletion_protection = true
  enable_access_logs         = true
  access_logs_s3_bucket      = "acme-prod-alb-logs"
  access_logs_s3_prefix      = "prod-alb"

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
| name | string | - | yes | Name of the Application Load Balancer |
| internal | bool | false | no | Whether the ALB is internal or internet-facing |
| load_balancer_type | string | application | no | Type of load balancer (application or network) |
| subnets | list(string) | - | yes | List of subnet IDs to attach to the ALB |
| security_groups | list(string) | [] | no | List of security group IDs to attach to the ALB |
| enable_deletion_protection | bool | false | no | Enable deletion protection |
| enable_http2 | bool | true | no | Enable HTTP/2 |
| enable_cross_zone_load_balancing | bool | true | no | Enable cross-zone load balancing |
| enable_access_logs | bool | false | no | Enable access logging to S3 |
| access_logs_s3_bucket | string | "" | no | S3 bucket for storing access logs |
| access_logs_s3_prefix | string | alb-logs | no | S3 prefix for storing access logs |
| tags | map(string) | {} | no | Tags to apply to all resources |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| alb_id | string | ID of the Application Load Balancer |
| alb_arn | string | ARN of the Application Load Balancer |
| alb_dns_name | string | DNS name of the Application Load Balancer |
| alb_zone_id | string | Zone ID of the Application Load Balancer |
| alb_security_groups | list(string) | Security groups attached to the ALB |
| alb_subnets | list(string) | Subnets attached to the ALB |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
- VPC and subnets already created
- Security groups for ALB already created

## Notes

- This module does not create listeners or target groups; use `alb-listener` and `alb-listener-rules` modules for that
- Follows enterprise naming convention: `{company}-{env}-{region}-{service}-{resource_type}`
- All resources are tagged for cost allocation and compliance
