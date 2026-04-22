# IAM Roles Module

## Overview
Tier 1 Primitive module that creates IAM roles with managed and inline policies.

## Module Architecture
- **Tier**: Primitive (Tier 1)
- **AWS Resources Created**:
  - aws_iam_role
  - aws_iam_role_policy_attachment
  - aws_iam_role_policy
  - aws_iam_instance_profile (optional for EC2)

## Usage

```hcl
module "ec2_role" {
  source = "../../modules/iam/roles"

  role_name = "acme-prod-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  managed_policies = [
    "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  ]

  inline_policies = {
    s3-access = jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Effect = "Allow"
        Action = "s3:*"
        Resource = "*"
      }]
    })
  }

  tags = {
    Environment = "prod"
  }
}
```

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| role_name | string | - | yes | Name of the IAM role |
| assume_role_policy | string | - | yes | Assume role policy JSON |
| managed_policies | list(string) | [] | no | List of managed policy ARNs |
| inline_policies | map(string) | {} | no | Map of inline policy names to JSON |
| max_session_duration | number | 3600 | no | Max session duration in seconds |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| role_arn | string | ARN of the IAM role |
| role_id | string | ID of the IAM role |
| role_name | string | Name of the IAM role |
| instance_profile_arn | string | ARN of instance profile (if EC2 role) |
| assume_role_policy_document | string | Assume role policy |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
