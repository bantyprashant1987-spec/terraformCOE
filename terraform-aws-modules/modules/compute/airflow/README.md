# Apache Airflow Compute Module

## Overview
Tier 2 Composite module that creates an AWS Airflow cluster using Auto Scaling Groups and EC2 instances.

## Module Architecture
- **Tier**: Composite (Tier 2)
- **AWS Resources Created**:
  - aws_autoscaling_group
  - aws_launch_template
  - aws_iam_role
  - aws_iam_instance_profile

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| cluster_name | string | - | yes | Name of the Airflow cluster |
| environment | string | - | yes | Environment (dev, stg, prod) |
| dag_s3_bucket | string | - | yes | S3 bucket for DAG files |
| logs_s3_bucket | string | - | yes | S3 bucket for logs |
| subnet_ids | list(string) | - | yes | Subnet IDs for EC2 instances |
| security_group_ids | list(string) | [] | no | Security group IDs |
| instance_type | string | t3.medium | no | EC2 instance type |
| min_instances | number | 1 | no | Minimum instances |
| max_instances | number | 3 | no | Maximum instances |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| cluster_name | string | Airflow cluster name |
| asg_name | string | Auto Scaling Group name |
| asg_arn | string | Auto Scaling Group ARN |
| launch_template_id | string | Launch template ID |
| iam_role_arn | string | IAM role ARN |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
- S3 buckets for DAGs and logs
- Subnets and security groups created
