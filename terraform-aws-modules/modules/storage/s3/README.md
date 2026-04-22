# S3 Bucket Module

## Overview
Tier 1 Primitive module that creates a secure AWS S3 bucket with versioning, encryption, and access controls.

## Module Architecture
- **Tier**: Primitive (Tier 1)
- **AWS Resources Created**:
  - aws_s3_bucket
  - aws_s3_bucket_acl
  - aws_s3_bucket_versioning
  - aws_s3_bucket_server_side_encryption_configuration
  - aws_s3_bucket_public_access_block
  - aws_s3_bucket_logging

## Usage

```hcl
module "s3_bucket" {
  source = "../../modules/storage/s3"

  bucket_name = "acme-prod-data-bucket-001"
  acl         = "private"

  enable_versioning = true
  enable_encryption = true
  sse_algorithm     = "AES256"
  block_public_access = true

  enable_logging          = true
  logging_target_bucket   = "acme-prod-logs-bucket"

  tags = {
    Environment = "prod"
    Purpose     = "data-storage"
  }
}
```

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| bucket_name | string | - | yes | Name of the S3 bucket |
| acl | string | private | no | Canned ACL |
| enable_versioning | bool | true | no | Enable versioning |
| enable_encryption | bool | true | no | Enable encryption |
| sse_algorithm | string | AES256 | no | SSE algorithm |
| block_public_access | bool | true | no | Block public access |
| enable_logging | bool | false | no | Enable access logging |
| logging_target_bucket | string | "" | no | Target bucket for logs |
| force_destroy | bool | false | no | Force destroy bucket |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| bucket_id | string | Bucket ID |
| bucket_arn | string | Bucket ARN |
| bucket_domain_name | string | Domain name |
| bucket_regional_domain_name | string | Regional domain name |
| bucket_region | string | Bucket region |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
