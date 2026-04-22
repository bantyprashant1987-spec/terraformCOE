terraform {
  required_version = ">= 1.7.0, < 2.0.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }

  # Backend can be configured in multiple ways:
  # 1. Using backend config at init time:
  #    terraform init -backend-config="bucket=acme-tfstate-dev-aps1" \
  #                   -backend-config="key=terraform.tfstate" \
  #                   -backend-config="region=ap-south-1"
  # 
  # 2. Using a backend config file:
  #    terraform init -backend-config=backend-dev-aps1.tf
  #
  # 3. Using environment-specific backend.tf files
  #    (See backend-dev-aps1.tf, backend-stg-aps1.tf, etc.)

  # Uncomment after running init with backend config:
  # backend "s3" {
  #   bucket         = "REPLACE_WITH_BUCKET_NAME"
  #   key            = "terraform.tfstate"
  #   region         = "REPLACE_WITH_REGION"
  #   dynamodb_table = "terraform-lock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = merge(
      var.common_tags,
      {
        Project     = var.project_name
        Environment = var.environment
        Region      = var.aws_region
        ManagedBy   = "Terraform"
        CreatedAt   = timestamp()
      }
    )
  }
}
