# ALB Visibility Validation Module

## Overview
Tier 1 Primitive validation module that checks ALB visibility (internal vs internet-facing).

## Module Architecture
- **Tier**: Primitive (Tier 1)
- **Category**: Security/Compliance
- **AWS Resources Referenced**: aws_lb (data source)

## Usage

```hcl
module "alb_visibility_check" {
  source = "../../modules/security/alb-visibility-validation"

  alb_arn             = module.alb.alb_arn
  allowed_visibility  = "internet-facing"
  enforce_checks      = true
}
```

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| alb_arn | string | - | yes | ARN of the ALB to check |
| allowed_visibility | string | internet-facing | no | Allowed visibility: internal or internet-facing |
| enforce_checks | bool | false | no | Whether to fail if validation fails |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| validation_passed | bool | Whether validation passed |
| alb_visibility | string | Current ALB visibility setting |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
