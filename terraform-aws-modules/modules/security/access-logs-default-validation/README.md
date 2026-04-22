# ALB Access Logs Default Validation Module

## Overview
Tier 1 Primitive validation module that checks if ALB access logs are properly configured with default S3 bucket.

## Module Architecture
- **Tier**: Primitive (Tier 1)
- **Category**: Security/Compliance
- **AWS Resources Referenced**: aws_lb (data source)

## Usage

```hcl
module "access_logs_validation" {
  source = "../../modules/security/access-logs-default-validation"

  alb_arn           = module.alb.alb_arn
  enforce_checks    = true

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| alb_arn | string | - | yes | ARN of the ALB to check |
| enforce_checks | bool | false | no | Whether to fail if access logs are not enabled |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| validation_passed | bool | Whether validation passed |
| access_logs_enabled | bool | Whether access logs are enabled |
| access_logs_bucket | string | S3 bucket for access logs |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
- ALB must be created and accessible

## Notes

- Set `enforce_checks = true` to fail deployment if validation fails
- Set `enforce_checks = false` for informational checks only
