# 👨‍💻 Developer Guide - Enterprise Terraform COE

> **Audience:** Software engineers, DevOps engineers, architects who build and maintain infrastructure code.

---

## 📊 Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                    ENTERPRISE TERRAFORM ARCHITECTURE             │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  terraform-aws-modules/  (CENTRAL MODULE LIBRARY)       │   │
│  ├─────────────────────────────────────────────────────────┤   │
│  │                                                           │   │
│  │  • networking/vpc/              (VPC, subnets, NAT)    │   │
│  │  • networking/alb/              (Load balancer)         │   │
│  │  • storage/s3/                  (S3 buckets)            │   │
│  │  • database/rds/                (RDS instances)         │   │
│  │  • compute/airflow/             (Airflow cluster)       │   │
│  │  • iam/roles/                   (IAM roles)             │   │
│  │                                                           │   │
│  └─────────────────────────────────────────────────────────┘   │
│                           ▲                                       │
│                           │                                       │
│                      (references)                                │
│                           │                                       │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  terraform-aws-infra/project/  (REUSABLE CODE)         │   │
│  ├─────────────────────────────────────────────────────────┤   │
│  │                                                           │   │
│  │  main.tf ─────────────► Calls modules based on params   │   │
│  │  variables.tf ────────► Defines all parameters          │   │
│  │  outputs.tf ──────────► Exports resource details        │   │
│  │  versions.tf ─────────► Provider configuration          │   │
│  │  *.tfvars ────────────► Environment-specific values     │   │
│  │                                                           │   │
│  └─────────────────────────────────────────────────────────┘   │
│                           ▼                                       │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  AWS Cloud  (Resources Created)                         │   │
│  ├─────────────────────────────────────────────────────────┤   │
│  │                                                           │   │
│  │  • VPC (acme-dev-aps1-vpc)                              │   │
│  │  • ALB (acme-dev-aps1-alb)                              │   │
│  │  • Subnets (public + private)                           │   │
│  │  • Security Groups                                      │   │
│  │  • NAT Gateway                                          │   │
│  │                                                           │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📁 Complete Directory Structure & Purpose

### 🎯 Directory Tree

```
terraformcoe/
│
├── 🔧 terraform-aws-modules/                 ← CENTRAL MODULE LIBRARY
│   ├── README.md                             (Module documentation)
│   └── modules/
│       ├── networking/
│       │   ├── vpc/                          (VPC with subnets, NAT, IGW)
│       │   │   ├── main.tf                   (AWS resource definitions)
│       │   │   ├── variables.tf              (Input variables for VPC module)
│       │   │   ├── outputs.tf                (VPC ID, subnet IDs, etc.)
│       │   │   ├── versions.tf               (Provider version constraints)
│       │   │   └── README.md                 (Module documentation)
│       │   ├── alb/                          (Application Load Balancer)
│       │   │   ├── main.tf
│       │   │   ├── variables.tf
│       │   │   ├── outputs.tf
│       │   │   ├── versions.tf
│       │   │   └── README.md
│       │   ├── alb-listener/                 (ALB Listeners - HTTP/HTTPS)
│       │   └── alb-listener-rules/           (ALB routing rules - path/host based)
│       ├── compute/
│       │   └── airflow/                      (Apache Airflow cluster with ASG)
│       │       ├── main.tf                   (Launch template, ASG, IAM)
│       │       ├── variables.tf
│       │       ├── outputs.tf
│       │       └── README.md
│       ├── storage/
│       │   └── s3/                           (S3 bucket with versioning/encryption)
│       │       ├── main.tf
│       │       ├── variables.tf
│       │       ├── outputs.tf
│       │       └── README.md
│       ├── database/
│       │   └── rds/                          (RDS - postgres/mysql/oracle/sqlserver)
│       │       ├── main.tf
│       │       ├── variables.tf
│       │       ├── outputs.tf
│       │       └── README.md
│       ├── iam/
│       │   └── roles/                        (IAM roles with managed/inline policies)
│       │       ├── main.tf
│       │       ├── variables.tf
│       │       ├── outputs.tf
│       │       └── README.md
│       └── security/                         (7 validation/compliance modules)
│           ├── alb-validation/
│           ├── access-logs-validation/
│           └── ... (other validators)
│
├── terraform-aws-infra/                      ← REUSABLE INFRASTRUCTURE CODE
│   ├── README.md                             (End-user quick start)
│   ├── TRULY_REUSABLE_GUIDE.md              (Architecture philosophy)
│   ├── COMPLETED_SETUP.md                    (Setup summary)
│   ├── ARCHITECTURE_COMPARISON.md            (Old vs new approach)
│   │
│   ├── CI-CD/                                ← CI/CD TEMPLATES FOR DEPLOYMENT
│   │   ├── README.md                         (CI/CD overview)
│   │   ├── .github/workflows/
│   │   │   └── terraform-deploy.yml          (GitHub Actions - workflow_dispatch)
│   │   ├── .gitlab-ci.yml                    (GitLab CI - manual triggers + approval)
│   │   ├── azure-pipelines.yml               (Azure Pipelines - environment approval)
│   │   ├── Jenkinsfile                       (Jenkins - parameterized pipeline)
│   │   ├── buildspec.yml                     (AWS CodeBuild - buildspec)
│   │   ├── CI-CD_INTEGRATION_GUIDE.md        (Detailed setup per platform)
│   │   └── QUICK_REFERENCE.md                (CI/CD commands)
│   │
│   └── project/                              ← SINGLE REUSABLE INFRASTRUCTURE
│       ├── main.tf                           (Entry point - Infrastructure definitions)
│       ├── variables.tf                      (Parameter definitions - all inputs)
│       ├── outputs.tf                        (Output values - VPC ID, ALB ARN, etc)
│       ├── versions.tf                       (Provider version & config)
│       ├── terraform.tfvars                  (Default parameter values)
│       │
│       ├── dev.tfvars                        (Development environment config)
│       ├── staging.tfvars                    (Staging environment config)
│       ├── prod.tfvars                       (Production - ap-south-1)
│       ├── prod-use1.tfvars                  (Production - us-east-1)
│       ├── prod-euw1.tfvars                  (Production - eu-west-1)
│       ├── dr.tfvars                         (Disaster recovery config)
│       ├── client-techcorp-prod.tfvars       (Multi-tenant example)
│       │
│       └── README.md                         (How to deploy)
│
└── .gitignore                                (Git ignore rules - excludes .tfstate, creds)

```

---

## � Data Flow Diagram

```
┌─────────────┐
│  Developer  │
│  writes code│
└──────┬──────┘
       │
       ▼
┌─────────────────────────┐
│ Commit to GitHub        │
│ (terraform-aws-infra)   │
└──────┬──────────────────┘
       │
       ▼
┌─────────────────────────────────────────┐
│ CI/CD Pipeline Triggered                │
│ (GitHub Actions / GitLab / Jenkins)     │
└──────┬──────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────┐
│ terraform apply -var-file="prod.tfvars" │
└──────┬──────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────┐
│ main.tf reads prod.tfvars parameters    │
│ • environment=prod                      │
│ • region=us-east-1                      │
│ • vpc_cidr_block=10.20.0.0/16          │
└──────┬──────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────┐
│ Generate name_prefix                    │
│ acme-prod-use1 (auto-generated)         │
└──────┬──────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────────────────┐
│ Call Modules from terraform-aws-modules/                    │
├──────────────────────────────────────────────────────────────┤
│ • module "vpc" ──────► creates acme-prod-use1-vpc           │
│ • module "alb" ──────► creates acme-prod-use1-alb           │
│ • module "sg" ───────► creates acme-prod-use1-alb-sg        │
│ • module "igw" ──────► creates acme-prod-use1-igw           │
└──────┬───────────────────────────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────┐
│ AWS Resources Created                   │
│ • VPC                                   │
│ • Subnets (public + private)            │
│ • Load Balancer                         │
│ • Security Groups                       │
│ • NAT Gateway                           │
│ • Route Tables                          │
└──────┬──────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────┐
│ State Stored in S3                      │
│ Bucket: acme-tfstate-prod-use1          │
└──────┬──────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────┐
│ Outputs Displayed                       │
│ • vpc_id                                │
│ • alb_dns_name                          │
│ • subnet_ids                            │
└─────────────────────────────────────────┘
```

---

## 🏗️ Module Architecture Diagram

```
┌──────────────────────────────────────────────────────────────────┐
│                   terraform-aws-modules/                         │
├──────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌─────────────────────────┐     ┌─────────────────────────┐   │
│  │  📁 networking/         │     │  📁 compute/            │   │
│  ├─────────────────────────┤     ├─────────────────────────┤   │
│  │ • vpc/          (15 res)│     │ • airflow/ (5 res)      │   │
│  │ • alb/          (8 res) │     └─────────────────────────┘   │
│  │ • alb-listener/ (3 res) │                                     │
│  │ • sg/           (6 res) │     ┌─────────────────────────┐   │
│  │ • igw/          (3 res) │     │  📁 database/           │   │
│  │ • nat/          (4 res) │     ├─────────────────────────┤   │
│  └─────────────────────────┘     │ • rds/ (1 res)          │   │
│                                   └─────────────────────────┘   │
│  ┌─────────────────────────┐     ┌─────────────────────────┐   │
│  │  📁 storage/            │     │  📁 iam/                │   │
│  ├─────────────────────────┤     ├─────────────────────────┤   │
│  │ • s3/ (1 bucket)        │     │ • roles/ (3 res)        │   │
│  │   - Versioning          │     │   - Policies            │   │
│  │   - Encryption          │     │   - Attachments         │   │
│  │   - Logging             │     └─────────────────────────┘   │
│  └─────────────────────────┘                                     │
│                                                                   │
└──────────────────────────────────────────────────────────────────┘
                                ▲
                                │
                           (imported by)
                                │
                    ┌───────────────────────┐
                    │  main.tf (reusable)   │
                    │  (one file for ALL    │
                    │   environments &      │
                    │   regions)            │
                    └───────────────────────┘
```

---

## 🔄 Parameter Flow Diagram

```
INPUT (any .tfvars file)
    │
    ├── project_name = "acme"
    ├── environment = "prod"
    ├── aws_region = "us-east-1"
    ├── vpc_cidr_block = "10.20.0.0/16"
    └── enable_alb = true
       │
       ▼
    main.tf Processing
    │
    ├─ locals {
    │  region_code = lookup(var.region_code_map, "us-east-1") = "use1"
    │  name_prefix = "acme-prod-use1"  ◄── AUTO-GENERATED
    │  }
    │
    ▼
    Pass Parameters to Modules
    │
    ├─ module "vpc" {
    │  name = local.name_prefix + "-vpc" = "acme-prod-use1-vpc"
    │  cidr_block = var.vpc_cidr_block = "10.20.0.0/16"
    │  tags = {Project: acme, Environment: prod}
    │  }
    │
    ├─ module "alb" {
    │  name = local.name_prefix + "-alb" = "acme-prod-use1-alb"
    │  vpc_id = module.vpc.vpc_id
    │  }
    │
    └─ ... (other modules)
       │
       ▼
    AWS Resources Created
       │
       ├─ aws_vpc "acme-prod-use1-vpc"
       ├─ aws_lb  "acme-prod-use1-alb"
       ├─ aws_subnet "acme-prod-use1-pub-1a"
       ├─ aws_subnet "acme-prod-use1-pri-1a"
       └─ ... (security groups, NAT, IGW, routes)
```

---

## 📊 Deployment Decision Tree

```
Want to deploy infrastructure?
    │
    ├─ YES ─► Which environment?
    │          │
    │          ├─ Development ──► Use dev.tfvars
    │          ├─ Staging ───────► Use staging.tfvars
    │          ├─ Production ────► Use prod.tfvars
    │          ├─ Multi-Tenant ─► Use client-{name}-prod.tfvars
    │          └─ Multi-Region ─► Use prod-use1.tfvars, prod-euw1.tfvars, etc.
    │               │
    │               ▼
    │          terraform init
    │               │
    │               ▼
    │          terraform plan -var-file="selected.tfvars"
    │               │
    │               ▼ (Review the plan)
    │               │
    │          terraform apply -var-file="selected.tfvars"
    │               │
    │               ▼
    │          Resources Created! ✓
    │
    └─ NO ──► Destroy?
             │
             ├─ YES ──► terraform destroy -var-file="prod.tfvars"
             └─ NO  ──► Done!
```

---

### 1️⃣ `terraform-aws-modules/` - Central Module Library

**Purpose:** Reusable, well-tested Terraform modules that abstract AWS complexity.

**Why separate?**
- Single source of truth for infrastructure components
- Tested and version-controlled independently
- Used by multiple projects/teams
- Easy to update once, benefits everyone

#### Structure of Each Module

**Example: `modules/networking/vpc/main.tf`**
```hcl
# This file contains actual AWS resource definitions
resource "aws_vpc" "this" {
  cidr_block           = var.cidr_block
  enable_dns_hostnames = var.enable_dns_hostnames
  # ... resource configuration
}

resource "aws_subnet" "public" {
  count             = length(var.public_subnet_cidrs)
  cidr_block        = var.public_subnet_cidrs[count.index]
  # ... subnet configuration
}
```

**`variables.tf`** - Defines inputs that users can configure
```hcl
variable "cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "Must be a valid CIDR block"
  }
}
```

**`outputs.tf`** - Exposes values for other modules to use
```hcl
output "vpc_id" {
  value = aws_vpc.this.id
  description = "VPC ID"
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}
```

**`versions.tf`** - Locks provider versions for consistency
```hcl
terraform {
  required_version = ">= 1.7.0, < 2.0.0"
  required_providers {
    aws = { version = "~> 5.40" }
  }
}
```

**`README.md`** - Module documentation for developers
- Input variables with examples
- Output values
- Resources created
- Usage examples

#### Module Categories

| Module | Location | Purpose | Resources |
|--------|----------|---------|-----------|
| **VPC** | networking/vpc | Virtual network | aws_vpc, aws_subnet, aws_nat_gateway |
| **ALB** | networking/alb | Load balancing | aws_lb, aws_lb_target_group |
| **ALB Listener** | networking/alb-listener | HTTP/HTTPS listeners | aws_lb_listener |
| **S3** | storage/s3 | Object storage | aws_s3_bucket, versioning, encryption |
| **RDS** | database/rds | Relational DB | aws_db_instance (multi-engine) |
| **IAM Roles** | iam/roles | Identity/permissions | aws_iam_role, aws_iam_role_policy |
| **Airflow** | compute/airflow | Orchestration | aws_autoscaling_group, aws_launch_template |
| **Validators** | security/* | Compliance checks | Custom validation logic |

---

### 2️⃣ `terraform-aws-infra/project/` - Reusable Infrastructure Entry Point

**Purpose:** Single infrastructure code that all teams/projects use. Parameters determine what gets deployed.

#### `main.tf` - Infrastructure Definitions

**What it does:**
1. Determines region code (aps1 from ap-south-1)
2. Generates resource names: `{project}-{env}-{region}-{service}`
3. Calls modules with appropriate parameters
4. Configures auto-tagging

**Example flow:**
```
Input: project=acme, environment=prod, region=us-east-1
    │
    ├─► region_code_map lookup ──► "use1"
    │
    ├─► name_prefix = "acme" + "prod" + "use1" ──► "acme-prod-use1"
    │
    ├─► vpc_name = "acme-prod-use1-vpc"
    │
    ├─► alb_name = "acme-prod-use1-alb"
    │
    └─► Apply common tags to ALL resources
           {Project: acme, Environment: prod, ManagedBy: Terraform}
```

**Key Variables in main.tf:**

| Category | Variable | Type | Purpose |
|----------|----------|------|---------|
| **Identity** | `project_name` | string | Prefix for all resource names (max 10 chars) |
| | `environment` | string | dev/stg/prod/dr - used in naming + tagging |
| **Location** | `aws_region` | string | AWS region (ap-south-1, us-east-1, etc.) |
| | `region_code_map` | map | Lookup: region → short code (aps1, use1, euw1) |
| **Network** | `vpc_cidr_block` | string | VPC network range (e.g., 10.0.0.0/16) |
| | `public_subnet_cidrs` | list | Subnets for ALB/NAT (min 2 for HA) |
| | `private_subnet_cidrs` | list | Subnets for internal apps |
| **Features** | `enable_alb` | bool | Create load balancer? |
| | `enable_nat_gateway` | bool | Create NAT for private internet? |
| **Optional** | `acm_certificate_arn` | string | HTTPS support (ARN of cert) |
| | `alb_internal` | bool | Internal LB (private) or public? |
| **Tagging** | `common_tags` | map | Applied to all resources |
  ↓
main.tf processes:
  - region_code = "use1"
  - name_prefix = "acme-prod-use1"
  ↓
Creates: acme-prod-use1-vpc
          acme-prod-use1-alb
          acme-prod-use1-sg
```

**Key code:**
```hcl
# Generate resource names automatically
locals {
  region_code = lookup(var.region_code_map, var.aws_region, substr(var.aws_region, 0, 4))
  name_prefix = "${var.project_name}-${var.environment}-${local.region_code}"
}

# Call module with parameters
module "vpc" {
  source = "../../terraform-aws-modules/modules/networking/vpc"
  
  cidr_block             = var.vpc_cidr_block
  public_subnet_cidrs    = var.public_subnet_cidrs
  private_subnet_cidrs   = var.private_subnet_cidrs
  name                   = "${local.name_prefix}-vpc"
  
  tags = merge(var.common_tags, { Name = "${local.name_prefix}-vpc" })
}
```

#### `variables.tf` - All Configuration Parameters

**What it does:** Defines every input parameter with validation rules.

**Parameter categories visualization:**

```
┌────────────────────────────────────────────────────────────┐
│              VARIABLE CATEGORIES                           │
├────────────────────────────────────────────────────────────┤
│                                                             │
│  🆔 IDENTITY VARIABLES (Naming)                           │
│  ├── project_name: "acme" (max 10 chars)                  │
│  ├── environment: "prod" (dev/stg/prod/dr)                │
│  └── aws_region: "us-east-1"                              │
│       │                                                     │
│       └──► GENERATES: "acme-prod-use1" (auto-naming!)     │
│                                                             │
│  🌐 NETWORKING VARIABLES (Connectivity)                   │
│  ├── vpc_cidr_block: "10.20.0.0/16"                       │
│  ├── public_subnet_cidrs: ["10.20.1.0/24", ...]          │
│  └── private_subnet_cidrs: ["10.20.10.0/24", ...]        │
│       │                                                     │
│       └──► CREATES: VPC + Subnets + Routes               │
│                                                             │
│  ✨ FEATURE FLAGS (Optional Components)                   │
│  ├── enable_alb: true/false                               │
│  ├── enable_nat_gateway: true/false                       │
│  ├── alb_internal: true/false                             │
│  └── acm_certificate_arn: "arn:aws:..." (for HTTPS)      │
│       │                                                     │
│       └──► CONTROLS: What gets deployed                  │
│                                                             │
│  🏷️  TAGGING VARIABLES (Cost/Compliance)                  │
│  └── common_tags: {CostCenter: Eng, ...}                  │
│       │                                                     │
│       └──► APPLIED TO: All AWS resources automatically    │
│                                                             │
└────────────────────────────────────────────────────────────┘
```

**Parameter categories code:**

```hcl
# 1. IDENTITY - Used for naming resources
variable "project_name" {
  type        = string
  description = "Project name (used in resource names)"
  validation {
    condition     = length(var.project_name) <= 10
    error_message = "Project name must be ≤10 characters"
  }
}

variable "environment" {
  type        = string
  description = "Environment: dev, stg, prod, dr"
  validation {
    condition     = contains(["dev", "stg", "prod", "dr"], var.environment)
    error_message = "Must be: dev, stg, prod, or dr"
  }
}

variable "aws_region" {
  type        = string
  description = "AWS region (ap-south-1, us-east-1, eu-west-1)"
}

# 2. NETWORKING - VPC and subnets
variable "vpc_cidr_block" {
  type        = string
  description = "CIDR block for VPC (e.g., 10.0.0.0/16)"
  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "Invalid CIDR format"
  }
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets (min 2)"
  validation {
    condition     = length(var.public_subnet_cidrs) >= 2
    error_message = "Minimum 2 public subnets required for HA"
  }
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private subnets"
}

# 3. FEATURES - Optional components
variable "enable_alb" {
  type        = bool
  default     = true
  description = "Create Application Load Balancer?"
}

variable "enable_nat_gateway" {
  type        = bool
  default     = true
  description = "Create NAT Gateway for private subnets?"
}

# 4. LOOKUP MAPS - Auto-convert region to short code
variable "region_code_map" {
  type        = map(string)
  default = {
    "ap-south-1"  = "aps1"
    "us-east-1"   = "use1"
    "eu-west-1"   = "euw1"
    "ap-southeast-1" = "apse1"
  }
  description = "Maps AWS region to short code for naming"
}

# 5. TAGGING - Applied to all resources
variable "common_tags" {
  type        = map(string)
  default     = { CostCenter = "Engineering" }
  description = "Tags applied to ALL resources"
}
  description = "Tags applied to ALL resources"
}
```

#### `outputs.tf` - Infrastructure Details to Export

**What it does:** Exports resource IDs, ARNs, DNS names for use by other systems.

**Outputs visualization:**

```
┌────────────────────────────────────────────────────────────┐
│           INFRASTRUCTURE OUTPUTS                           │
├────────────────────────────────────────────────────────────┤
│                                                             │
│  AFTER "terraform apply":                                 │
│                                                             │
│  📍 VPC OUTPUTS                                            │
│  ├── vpc_id: "vpc-0a1b2c3d4e5f6g7h8"                     │
│  ├── vpc_cidr_block: "10.20.0.0/16"                       │
│  └── vpc_name: "acme-prod-use1-vpc"                       │
│                                                             │
│  🌐 SUBNET OUTPUTS                                         │
│  ├── public_subnet_ids: ["subnet-pub-1", "subnet-pub-2"] │
│  ├── private_subnet_ids: ["subnet-pri-1", "subnet-pri-2"]│
│  └── natgw_ips: ["52.1.2.3", "52.1.2.4"]                 │
│                                                             │
│  ⚖️  LOAD BALANCER OUTPUTS                                 │
│  ├── alb_arn: "arn:aws:elasticloadbalancing:..."         │
│  ├── alb_dns_name: "acme-prod-use1-alb-123456.us-east-1..│
│  └── alb_sg_id: "sg-0abc123def456"                        │
│                                                             │
│  📊 DEPLOYMENT INFO                                        │
│  ├── deployment_id: "acme-prod-use1"                      │
│  ├── deployed_at: "2025-01-15T10:30:00Z"                  │
│  └── terraform_version: "1.7.4"                           │
│                                                             │
└────────────────────────────────────────────────────────────┘
```

**Output code example:**

```hcl
# VPC Information
output "vpc_id" {
  value       = module.vpc.vpc_id
  description = "VPC ID created"
}

output "vpc_cidr_block" {
  value       = module.vpc.cidr_block
  description = "VPC CIDR block"
}

# Subnet Information (useful for connecting other resources)
output "public_subnet_ids" {
  value       = module.vpc.public_subnet_ids
  description = "List of public subnet IDs (for ALB)"
}

output "private_subnet_ids" {
  value       = module.vpc.private_subnet_ids
  description = "List of private subnet IDs (for apps)"
}

# Load Balancer Details (for routing traffic)
output "alb_dns_name" {
  value       = try(module.alb[0].alb_dns_name, null)
  description = "DNS name to access the load balancer"
}

output "alb_arn" {
  value       = try(module.alb[0].alb_arn, null)
  description = "ARN of the load balancer"
}

# Deployment Metadata
output "deployment_info" {
  value = {
    deployment_id   = local.name_prefix
    environment     = var.environment
    region          = var.aws_region
    deployed_at     = timestamp()
    managed_by      = "Terraform"
  }
  description = "Deployment metadata"
}
```

---

#### versions.tf - Provider Configuration

**What it does:** Locks provider versions, configures AWS provider with auto-tagging.

```hcl
terraform {
  required_version = ">= 1.7.0, < 2.0.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }
  
  # Backend: State stored in S3
  backend "s3" {
    bucket         = "acme-tfstate-prod"
    key            = "infrastructure/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

provider "aws" {
  region = var.aws_region
  
  # Default tags applied to ALL resources
  default_tags {
    tags = merge(var.common_tags, {
      Project   = var.project_name
      Environment = var.environment
      ManagedBy = "Terraform"
    })
  }
}
```

---

### 3️⃣ `.tfvars Files` - Environment-Specific Parameters

**Purpose:** Store different parameter values for each deployment scenario.

**Why multiple .tfvars files?**
- **Single code** (main.tf never changes)
- **Multiple deployments** (dev, stg, prod, multi-region, multi-tenant)
- **No duplication** (parameters in .tfvars, not hardcoded)

**Standard .tfvars files provided:**

| File | Use Case | Region | VPC CIDR | Notes |
|------|----------|--------|---------|-------|
| **dev.tfvars** | Development | ap-south-1 | 10.0.0.0/16 | Quick testing, all features |
| **staging.tfvars** | Pre-production | ap-south-1 | 10.1.0.0/16 | Mirrors prod config |
| **prod.tfvars** | Production | ap-south-1 | 10.2.0.0/16 | Deletion protection ON |
| **prod-use1.tfvars** | Production (US) | us-east-1 | 10.20.0.0/16 | Multi-region HA |
| **prod-euw1.tfvars** | Production (EU) | eu-west-1 | 10.21.0.0/16 | Multi-region HA |
| **dr.tfvars** | Disaster Recovery | us-east-1 | 10.3.0.0/16 | Warm standby |
| **client-techcorp-prod.tfvars** | Multi-tenant | ap-south-1 | 10.50.0.0/16 | Client-specific |
| **terraform.tfvars** | Default values | ap-south-1 | 10.0.0.0/16 | Fallback config |

**Example dev.tfvars:**
```hcl
# Identity
project_name = "acme"
environment  = "dev"
aws_region   = "ap-south-1"

# Networking
vpc_cidr_block = "10.0.0.0/16"
public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]

# Features (all enabled for dev)
enable_alb = true
enable_nat_gateway = true

# Tags
common_tags = {
  CostCenter  = "Engineering"
  Owner       = "DevOps"
  Environment = "Development"
}
```

**Example prod.tfvars:**
```hcl
# Identity
project_name = "acme"
environment  = "prod"
aws_region   = "ap-south-1"

# Networking (larger for production)
vpc_cidr_block = "10.2.0.0/16"
public_subnet_cidrs = ["10.2.1.0/24", "10.2.2.0/24"]
private_subnet_cidrs = ["10.2.10.0/24", "10.2.11.0/24", "10.2.12.0/24"]

# Features
enable_alb = true
enable_nat_gateway = true
alb_internal = false  # Public ALB

# ACM Certificate for HTTPS
acm_certificate_arn = "arn:aws:acm:ap-south-1:123456789012:certificate/12345678-1234-1234-1234-123456789012"

# Tags
common_tags = {
  CostCenter  = "Engineering"
  Owner       = "Platform"
  Environment = "Production"
  Compliance  = "Required"
  Backup      = "Daily"
}
```

---

### 4️⃣ `.tfvars File Naming Convention`

**Pattern:** `{project}-{environment}-{region_short}.tfvars`

```
┌────────────────────────────────────────────────────────────┐
│         NAMING CONVENTION EXAMPLES                         │
├────────────────────────────────────────────────────────────┤
│                                                             │
│  ✅ CORRECT NAMES:                                         │
│  ├── dev.tfvars              (development environment)    │
│  ├── staging.tfvars          (staging environment)        │
│  ├── prod.tfvars             (production asia-pacific)    │
│  ├── prod-use1.tfvars        (production us-east-1)       │
│  ├── prod-euw1.tfvars        (production eu-west-1)       │
│  ├── dr.tfvars               (disaster recovery)          │
│  ├── client-techcorp-prod.tfvars (multi-tenant)           │
│  └── terraform.tfvars        (default values)             │
│                                                             │
│  ❌ WRONG NAMES:                                           │
│  ├── environment.tfvars      (too vague)                   │
│  ├── production-us.tfvars    (region not abbreviated)     │
│  └── dev-env-1a.tfvars       (too complex)               │
│                                                             │
└────────────────────────────────────────────────────────────┘
```

---

### 5️⃣ How to Deploy Using .tfvars Files

**Basic deployment workflow:**

```
STEP 1: Choose .tfvars file
        │
        └──► prod.tfvars
             prod-use1.tfvars
             staging.tfvars
             etc.
             │
             ▼
STEP 2: Initialize Terraform
        $ terraform init
        │
        ▼
STEP 3: Plan the infrastructure
        $ terraform plan -var-file="prod.tfvars"
        │ (review 50 resources to create)
        │
        ▼
STEP 4: Apply the infrastructure
        $ terraform apply -var-file="prod.tfvars"
        │ (creates 50 AWS resources)
        │
        ▼
STEP 5: Use outputs
        $ terraform output vpc_id
        $ terraform output alb_dns_name
        │
        ▼
DONE! Infrastructure is live
```

---

## 🔐 Security Best Practices
output "vpc_id" {
  value = module.vpc.vpc_id
  description = "VPC ID"
}

output "vpc_cidr" {
  value = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
  description = "Public subnet IDs (for load balancer)"
}

output "alb_arn" {
  value = try(module.alb[0].alb_arn, null)
  description = "ALB ARN (null if ALB disabled)"
}

output "alb_dns_name" {
  value = try(module.alb[0].alb_dns_name, null)
}

output "deployment_info" {
  value = {
    project     = var.project_name
    environment = var.environment
    region      = var.aws_region
    name_prefix = local.name_prefix
  }
}
```

#### `versions.tf` - Provider Configuration

**What it does:** Locks Terraform and provider versions + configures AWS provider.

```hcl
terraform {
  required_version = ">= 1.7.0, < 2.0.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }
  
  backend "s3" {
    # S3 backend config - can be overridden with -backend-config
  }
}

provider "aws" {
  region = var.aws_region
  
  # Auto-tag ALL resources
  default_tags {
    tags = merge(var.common_tags, {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    })
  }
}
```

#### `.tfvars` Files - Environment-Specific Parameters

**What they do:** Store parameter values for specific environments/projects.

**Example: `dev.tfvars`**
```hcl
# Identity
project_name = "acme"
environment  = "dev"
aws_region   = "ap-south-1"

# Networking
vpc_cidr_block       = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]

# Features
enable_alb           = true
enable_nat_gateway   = true
alb_internal         = false

# Tags
common_tags = {
  CostCenter = "Engineering"
  Owner      = "DevTeam"
  Environment = "Development"
}
```

**Example: `prod-use1.tfvars`** (Production in US)
```hcl
project_name = "acme"
environment  = "prod"
aws_region   = "us-east-1"

vpc_cidr_block       = "10.20.0.0/16"
public_subnet_cidrs  = ["10.20.1.0/24", "10.20.2.0/24"]
private_subnet_cidrs = ["10.20.10.0/24", "10.20.11.0/24"]

enable_alb           = true
enable_nat_gateway   = true
alb_internal         = false
```

---

### 3️⃣ `terraform-aws-infra/CI-CD/` - Deployment Automation

**Purpose:** Golden templates for deploying infrastructure via CI/CD platforms.

#### GitHub Actions (`.github/workflows/terraform-deploy.yml`)

**Triggers:** Manual workflow dispatch with parameters

```yaml
on:
  workflow_dispatch:
    inputs:
      environment:
        description: 'Environment'
        options: [dev, stg, prod]
      action:
        description: 'Terraform action'
        options: [plan, apply, destroy]
```

**Flow:**
1. User selects environment and action
2. GitHub Actions configures AWS credentials via OIDC
3. Installs Terraform
4. Runs: `terraform apply -var-file="prod.tfvars"`
5. Collects outputs

#### GitLab CI (`.gitlab-ci.yml`)

**Triggers:** Branch-based + manual

```yaml
validate:
  script: terraform validate
  only: [merge_requests]

plan:prod:
  script: terraform plan -var-file="prod.tfvars"
  when: manual
  only: [main]

apply:prod:
  script: terraform apply -var-file="prod.tfvars"
  when: manual
  only: [main]
```

#### Azure Pipelines (`azure-pipelines.yml`)

**Triggers:** UI parameters + approvals

#### Jenkins (`Jenkinsfile`)

**Triggers:** Parameterized builds

#### AWS CodeBuild (`buildspec.yml`)

**Triggers:** Git push or CodePipeline

---

## 🔧 How Developers Extend This

### Use Case 1: Add RDS to main.tf

**Steps:**
1. Check `terraform-aws-modules/modules/database/rds/` exists
2. Add to `terraform-aws-infra/project/main.tf`:

```hcl
module "rds" {
  source = "../../terraform-aws-modules/modules/database/rds"
  
  identifier           = "${local.name_prefix}-db"
  engine               = var.rds_engine
  engine_version       = var.rds_version
  instance_class       = var.rds_instance_class
  allocated_storage    = var.rds_storage
  db_name              = var.rds_db_name
  username             = var.rds_username
  password             = var.rds_password
  
  db_subnet_group_name = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.rds[0].id]
  
  tags = merge(var.common_tags, { Name = "${local.name_prefix}-db" })
}
```

3. Add variables to `variables.tf`:
```hcl
variable "rds_engine" { default = "postgres" }
variable "rds_version" { default = "14.7" }
variable "rds_instance_class" { default = "db.t3.micro" }
# ... etc
```

4. Add to `.tfvars` files with values
5. Deploy: `terraform apply -var-file="prod.tfvars"`

### Use Case 2: Create New Module

**Steps:**
1. Create in `terraform-aws-modules/modules/category/new-module/`
2. Create 5 files: main.tf, variables.tf, outputs.tf, versions.tf, README.md
3. Test independently
4. Reference in `terraform-aws-infra/project/main.tf`
5. Add parameters to `variables.tf`
6. Add to `.tfvars` files

### Use Case 3: Support New Region

**Steps:**
1. Add to `region_code_map` in `variables.tf`:
```hcl
variable "region_code_map" {
  default = {
    # ... existing
    "ap-northeast-1" = "apne1"  # Tokyo
  }
}
```

2. Create new `.tfvars`:
```bash
cp prod.tfvars prod-apne1.tfvars
# Edit: aws_region = "ap-northeast-1"
```

3. Deploy: `terraform apply -var-file="prod-apne1.tfvars"`

### Use Case 4: Multi-Tenant Support

**Steps:**
1. Create `.tfvars` per client:
```bash
cp prod.tfvars client-techcorp-prod.tfvars
# Edit: project_name = "techcorp"
```

2. Deploy: `terraform apply -var-file="client-techcorp-prod.tfvars"`

---

## 🏗️ Architecture Patterns

### Pattern 1: Parameter-Driven Naming
```
Input: project=acme, env=prod, region=us-east-1
  ↓
locals.region_code = "use1"
locals.name_prefix = "acme-prod-use1"
  ↓
Resources: acme-prod-use1-vpc, acme-prod-use1-alb, ...
```

### Pattern 2: Feature Flags
```hcl
# Control what gets deployed
variable "enable_alb" { default = true }

# In main.tf
module "alb" {
  count = var.enable_alb ? 1 : 0
  # ... only creates if enabled
}
```

### Pattern 3: Conditional Configuration
```hcl
# Different settings per environment
enable_deletion_protection = var.environment == "prod" ? true : false
```

### Pattern 4: Lookup Maps
```hcl
# Auto-convert full region name to short code
region_code = lookup(var.region_code_map, var.aws_region, "unknown")
```

---

## 📋 Best Practices

### 1. Module Structure
- ✅ Each module = single responsibility
- ✅ Inputs fully parameterized
- ✅ Outputs comprehensive
- ✅ Validation rules enforced
- ❌ No hard-coded values

### 2. Naming Conventions
- ✅ `{project}-{environment}-{region_code}-{service}`
- ✅ Lowercase, hyphens only
- ✅ Max 64 chars (AWS constraint)
- ✅ Consistent across all resources

### 3. State Management
- ✅ Remote S3 backend
- ✅ DynamoDB locking
- ✅ Versioning enabled
- ✅ Encryption enabled
- ✅ Separate state per environment

### 4. Tagging
- ✅ All resources tagged automatically
- ✅ Standard tags: Project, Environment, Owner
- ✅ Use `default_tags` in provider

### 5. Validation
- ✅ Input validation in variables.tf
- ✅ Check CIDR format
- ✅ Enforce min/max values
- ✅ Validate environment names

### 6. Documentation
- ✅ README.md in each module
- ✅ Comments for complex logic
- ✅ Variable descriptions
- ✅ Output descriptions

---

## 🔐 Security Considerations

### 1. State File Security
```hcl
# Enable encryption
server_side_encryption_enabled = true
sse_algorithm = "AES256"

# Enable versioning
versioning_enabled = true

# Restrict access
block_public_access = true
```

### 2. IAM Permissions
```hcl
# Minimal permissions for CI/CD
{
  "Effect": "Allow",
  "Action": [
    "s3:GetObject",
    "s3:PutObject",
    "dynamodb:GetItem",
    "dynamodb:PutItem"
  ],
  "Resource": [
    "arn:aws:s3:::tfstate-bucket/*",
    "arn:aws:dynamodb:region:account:table/terraform-lock"
  ]
}
```

### 3. Secrets Management
- ❌ Never commit AWS keys
- ✅ Use IAM roles (CI/CD)
- ✅ Use AWS Secrets Manager
- ✅ Use HashiCorp Vault

### 4. Resource Security
```hcl
# Enable encryption by default
enable_encryption = true

# Restrict access
enable_versioning = true
block_public_access = true
```

---

## 🧪 Testing

### Unit Testing
```bash
# Validate Terraform syntax
terraform validate

# Format check
terraform fmt -check
```

### Integration Testing
```bash
# Plan without applying
terraform plan -var-file="dev.tfvars"

# Check for errors
echo $?  # 0 = success
```

### Compliance Testing
```bash
# Use tflint for best practices
tflint --init
tflint
```

---

## 📊 File Dependencies

```
variables.tf
    ↓
main.tf (uses variables)
    ├── calls module "vpc" (source = ../../terraform-aws-modules/modules/networking/vpc)
    ├── calls module "alb" (source = ../../terraform-aws-modules/modules/networking/alb)
    └── creates aws_security_group
    ↓
outputs.tf (exports from main.tf)
    ↓
.tfvars (provides values to variables.tf)
```

---

## 🚀 Deployment Flow

```
Developer writes code in main.tf
    ↓
Commits to GitHub
    ↓
CI/CD triggered (GitHub Actions, GitLab, etc)
    ↓
Runs: terraform apply -var-file="prod.tfvars"
    ↓
main.tf reads prod.tfvars
    ↓
Calls modules with parameters
    ↓
AWS resources created
    ↓
State stored in S3
    ↓
Outputs displayed
```

---

## ✅ Developer Checklist

- [ ] Understand main.tf structure
- [ ] Understand variables.tf validation
- [ ] Know module locations
- [ ] Can add new module to main.tf
- [ ] Can create new .tfvars for new environment
- [ ] Can explain name_prefix generation
- [ ] Know state backend configuration
- [ ] Understand output exports
- [ ] Can troubleshoot validation errors
- [ ] Can review and approve infrastructure changes

---

This is your reference guide for building and maintaining this infrastructure platform! 🚀
