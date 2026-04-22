# Terraform CoE - Enterprise Architecture

Complete implementation of the **Enterprise Terraform Strategy Review** standard with two-repository architecture for scalable infrastructure as code.

## 🏗️ Project Structure

```
terraformcoe/
├── terraform-aws-modules/          ← Reusable module library (Tier 1 & Tier 2)
│   └── modules/
│       ├── networking/
│       │   ├── alb/
│       │   ├── alb-listener/
│       │   ├── alb-listener-rules/
│       │   └── vpc/
│       ├── security/
│       │   ├── alb-validation/
│       │   ├── access-logs-default-validation/
│       │   ├── alb-visibility-validation/
│       │   ├── https-listener-certificate-validation/
│       │   ├── load-balancer-default-validation/
│       │   ├── load-balancer-listener-default-validation/
│       │   └── load-balancer-apigw-integration-validation/
│       ├── compute/
│       │   └── airflow/
│       ├── iam/
│       │   └── roles/
│       ├── storage/
│       │   └── s3/
│       └── database/
│           └── rds/
│
├── terraform-aws-infra/            ← Single reusable project for all deployments
│   ├── project/                    ← One infrastructure code (NEVER CHANGES)
│   │   ├── main.tf                 ← Infrastructure definitions (used for everything)
│   │   ├── variables.tf            ← Parameterized (environment, region, project_name)
│   │   ├── outputs.tf
│   │   ├── versions.tf
│   │   ├── terraform.tfvars        ← Default parameters (can override with -var flags)
│   │   ├── deploy.ps1              ← Deployment automation (PowerShell)
│   │   ├── deploy.sh               ← Deployment automation (Bash)
│   │   └── README.md
│   │
│   ├── TRULY_REUSABLE_GUIDE.md     ← How runtime parameters work
│   ├── ARCHITECTURE_COMPARISON.md  ← Old vs new approaches
│   └── README.md
│
└── README.md (this file)
```

## 🎯 Two-Repo Strategy

### Repository 1: terraform-aws-modules (Library)

**Purpose:** Versioned, reusable infrastructure building blocks

**Characteristics:**
- ✅ No environment knowledge (dev/stg/prod agnostic)
- ✅ Versioned with Git tags: `modules/{name}/v1.0.0`
- ✅ Changes slowly, thoroughly tested
- ✅ Consumed by terraform-aws-infra via source references
- ✅ Three-tier module hierarchy (Tier 1 & Tier 2)

**Module Hierarchy:**
- **Tier 1 - Primitive:** Single AWS resource + dependencies (no module references)
  - alb-listener, alb-listener-rules
- **Tier 2 - Composite:** Groups of primitives forming logical units
  - VPC (vpc + subnets + igw + nat + routes), ALB, Validation modules

### Repository 2: terraform-aws-infra (Deployment)

**Purpose:** Deploy infrastructure with runtime parameters

**Characteristics (NEW APPROACH):**
- ✅ **Single infrastructure code** - one main.tf for all deployments
- ✅ **Runtime parameters** - environment, region, project_name passed via CLI
- ✅ **Zero code duplication** - not a single duplicate code line
- ✅ **Truly reusable** - use same code for different projects/companies
- ✅ **Parameter-driven** - all variations through -var flags, not separate files
- ✅ **Isolated state** - per environment/region automatically
- ✅ **Protected** - branch rules and access controls

**Deployment:**
```bash
# Deploy to any combination of environment/region/project - SAME CODE
./deploy.sh -e dev -a apply                    # Dev in ap-south-1
./deploy.sh -e prod -r us-east-1 -a apply     # Prod in us-east-1
./deploy.sh -p techcorp -e dev -a apply       # Different company
./deploy.sh --vpc-cidr 10.1.0.0/16 -a apply   # Custom network
```

**One code. Infinite deployments.**

**Compare approaches:** See [TRULY_REUSABLE_GUIDE.md](terraform-aws-infra/TRULY_REUSABLE_GUIDE.md) for detailed explanation.

## 📋 Quick Reference

### Naming Convention

```
{company}-{env}-{region_short}-{service}-{resource_type}-{index}
```

**Examples:**
- VPC: `acme-prod-aps1-core-vpc`
- ALB: `acme-stg-aps1-core-alb`
- Subnet: `acme-dev-aps1-core-subnet-pub-01`

**Environment Codes:** dev, stg, prod, dr  
**Region Codes:** aps1 (ap-south-1), use1 (us-east-1), euw1 (eu-west-1)

### Module Structure (All Modules)

Every module follows this pattern:

```
modules/{category}/{module_name}/
├── main.tf              ← Resource definitions
├── variables.tf         ← Typed inputs with validation
├── outputs.tf           ← Output values
├── versions.tf          ← Version constraints (Terraform 1.7+, AWS 5.40+)
└── README.md            ← Documentation & examples
```

### State Management

Isolated state per environment:

```
s3://acme-tfstate-dev-aps1/
s3://acme-tfstate-stg-aps1/
s3://acme-tfstate-prod-aps1/
```

Each bucket has:
- ✅ Versioning enabled
- ✅ Access logging
- ✅ DynamoDB lock table
- ✅ No direct human write access

## 🚀 Getting Started

### 1. Deploy Development Environment

```bash
cd terraform-aws-infra/environments/dev/ap-south-1

# Initialize
terraform init

# Plan
terraform plan -var-file="terraform.tfvars"

# Apply
terraform apply -var-file="terraform.tfvars"
```

### 2. Deploy Staging

```bash
cd terraform-aws-infra/environments/stg/ap-south-1

terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

### 3. Deploy Production

```bash
cd terraform-aws-infra/environments/prod/ap-south-1

terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

## 📚 Documentation

### For Module Usage
See `terraform-aws-modules/README.md` and individual module README.md files

**Available Modules:**
- Networking: alb, alb-listener, alb-listener-rules, vpc
- Security: alb-validation

### For Deployment Workflows
See `terraform-aws-infra/README.md`

**Topics Covered:**
- Environment isolation & state management
- Variable hierarchy & secrets handling
- Branching strategy & CI/CD
- Troubleshooting & best practices

### Strategic Reference
- Enterprise Terraform Strategy Review (terraformfolderstructure_v1.xlsx)

## 🔒 Key Principles

### Do's ✅

- ✅ Each environment/region is independent
- ✅ Apply only at `environments/{env}/{region}/` level
- ✅ Use terraform.tfvars for non-sensitive config
- ✅ Use AWS Secrets Manager for sensitive values
- ✅ Tag all resources for cost allocation
- ✅ Enable deletion protection on production resources
- ✅ Require 2+ approvals before prod deployments
- ✅ Use terraform_remote_state for cross-environment reads

### Don'ts ❌

- ❌ Never apply from root or environments folder
- ❌ Never hardcode account IDs, ARNs, or region names
- ❌ Never commit secrets to Git
- ❌ Never reference Tier 1 modules from other Tier 1 modules
- ❌ Never apply from local machines to production
- ❌ Never modify state files directly
- ❌ Never store credentials in terraform.tfvars

## 📖 Requirements

- **Terraform:** >= 1.7.0, < 2.0.0
- **AWS Provider:** >= 5.40
- **AWS CLI:** v2 (configured with credentials)
- **Git:** For version control & tagging
- **AWS Account:** With appropriate IAM roles & permissions

## 🛠️ Development Workflow

### Adding a New Module

1. Create `modules/{category}/{module_name}/` in terraform-aws-modules
2. Create all 5 files: main.tf, variables.tf, outputs.tf, versions.tf, README.md
3. Ensure no hardcoded values, include validation blocks
4. Test with `terraform validate` and `terraform plan`
5. Create PR with examples in description
6. Tag release: `git tag modules/{module_name}/v1.0.0`

### Adding a New Environment

1. Create `environments/{env}/{region_short}/` in terraform-aws-infra
2. Copy template files from existing environment
3. Update terraform.tfvars for new environment
4. Create S3 bucket & DynamoDB table for state
5. Configure backend in versions.tf
6. Run `terraform init`

## 📞 Support & Maintenance

- **Module Library Owner:** platform-team
- **Questions:** Check module README files first
- **Issues:** Contact platform-team
- **Compliance:** Reference Enterprise Terraform Strategy Review

## 📜 Enterprise Standards Compliance

This implementation adheres to:

✅ **Repository Structure**
- ✅ Two-repo architecture (library + deployment)
- ✅ Module versioning with Git tags
- ✅ No environment knowledge in modules

✅ **Module Design**
- ✅ Three-tier hierarchy (Tier 1 & Tier 2)
- ✅ Standard file structure
- ✅ Type constraints & validation
- ✅ Zero hardcoded values

✅ **State Management**
- ✅ One state per environment per region
- ✅ S3 versioning & access logging
- ✅ DynamoDB locking
- ✅ No human direct access

✅ **Deployment**
- ✅ Environment isolation
- ✅ Branching strategy with protection rules
- ✅ Naming conventions
- ✅ Tag-based cost allocation

---

**Version:** 1.0.0  
**Last Updated:** 2026-04-20  
**Status:** Production Ready  
**Maintained By:** platform-team
