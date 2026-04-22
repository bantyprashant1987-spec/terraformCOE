# ALB Validation Module

## Overview
Tier 2 Composite module that validates ALB security and compliance posture. Performs checks for HTTPS listeners, access logging, and deletion protection.

## Module Architecture
- **Tier**: Composite (Tier 2)
- **Dependencies**: Existing ALB
- **AWS Resources Referenced**:
  - `aws_lb` (data source) - For validation

## Usage

```hcl
module "alb_validation" {
  source = "../../modules/security/alb-validation"

  alb_arn = module.alb.alb_arn

  check_https_listener         = true
  check_access_logs            = true
  check_deletion_protection    = true
  enforce_checks               = true

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| alb_arn | string | - | yes | ARN of the ALB to validate |
| check_https_listener | bool | true | no | Check if HTTPS listener is configured |
| check_access_logs | bool | true | no | Check if access logs are enabled |
| check_deletion_protection | bool | false | no | Check if deletion protection is enabled |
| enforce_checks | bool | false | no | Whether to enforce validation checks (fail on violation) |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| validation_passed | bool | Whether all validations passed |
| validation_summary | map(any) | Summary of validation checks performed |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
- ALB already created and accessible

## Notes

- This is a validation module for compliance and security checks
- Set `enforce_checks = true` to fail the deployment if validations don't pass
- Set `enforce_checks = false` to run checks without failing (informational)
- Ideal for use in CI/CD pipelines to enforce compliance standards
