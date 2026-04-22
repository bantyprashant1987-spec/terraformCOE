# terraform-aws-modules

**Enterprise Terraform Module Library (Tier 1 & Tier 2)**

A versioned, reusable library of AWS infrastructure modules following the Enterprise Terraform Strategy. This repository contains all reusable infrastructure building blocks and is consumed by `terraform-aws-infra` deployment layer.

## Repository Architecture

### Two-Repo Strategy

```
terraform-aws-modules (Library)
  └── No environment knowledge
  └── Versioned with Git tags (e.g., modules/vpc/v1.0.0)
  └── Referenced by terraform-aws-infra via source paths
  
terraform-aws-infra (Deployment)
  └── Environment-specific configurations
  └── Consumes versioned modules
  └── Changes frequently as teams add environments/regions
```

## Module Hierarchy

### Tier 1 - Primitive Modules
Single AWS resource + direct dependencies. No module-to-module references.

- **modules/networking/alb-listener/** - Single ALB listener resource
- **modules/networking/alb-listener-rules/** - ALB listener rules

### Tier 2 - Composite Modules
Group of primitives forming a logical unit. Composes Tier 1 modules.

- **modules/networking/alb/** - ALB + security configurations
- **modules/networking/vpc/** - VPC + subnets + NAT + route tables
- **modules/security/alb-validation/** - ALB compliance validation

## Module Structure

Every module follows this standard structure:

```
modules/{category}/{module_name}/
├── main.tf              # Resource definitions
├── variables.tf         # Input variables with descriptions & validation
├── outputs.tf           # Output values
├── versions.tf          # Terraform & provider version constraints
└── README.md            # Documentation with usage examples
```

### Required Files Checklist

- ✅ `main.tf` - Terraform resources
- ✅ `variables.tf` - All variables must have descriptions & types
- ✅ `outputs.tf` - All output values documented
- ✅ `versions.tf` - Terraform >= 1.7.0, < 2.0.0 and aws ~> 5.40
- ✅ `README.md` - Inputs, outputs, usage examples

### Module Rules

1. **No Hardcoded Values** - Every configurable value is a variable
2. **No Module References** - Tier 1 modules are standalone; only root configs compose modules
3. **Type Constraints** - All variables have `type` and `description`
4. **Validation** - Complex variables have `validation` blocks
5. **Zero Assumptions** - Never assume resources exist; require them as inputs

## Quick Start

### Using a Module

```hcl
module "vpc" {
  source = "../../modules/networking/vpc"

  name               = "acme-prod-aps1-core-vpc"
  cidr_block         = "10.0.0.0/16"
  enable_nat_gateway = true

  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
  availability_zones   = ["ap-south-1a", "ap-south-1b"]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

### Adding a New Module

1. Create folder: `modules/{category}/{module_name}/`
2. Create all 5 required files (main.tf, variables.tf, outputs.tf, versions.tf, README.md)
3. Ensure no hardcoded values
4. Include complete validation in variables
5. Document all inputs/outputs with examples in README.md
6. Tag release: `git tag modules/{module_name}/v1.0.0`

## Available Modules

### Networking

| Module | Tier | Description |
|--------|------|-------------|
| alb | Tier 2 | Application Load Balancer |
| alb-listener | Tier 1 | ALB Listener (HTTP/HTTPS) |
| alb-listener-rules | Tier 1 | ALB Listener Rules (path/host-based routing) |
| vpc | Tier 2 | VPC with subnets, IGW, NAT, route tables |

### Security & Validation

| Module | Tier | Description |
|--------|------|-------------|
| alb-validation | Tier 2 | ALB compliance and security checks |
| access-logs-default-validation | Tier 1 | ALB access logs validation |
| alb-visibility-validation | Tier 1 | ALB visibility (internal/external) validation |
| https-listener-certificate-validation | Tier 1 | HTTPS listener certificate validation |
| load-balancer-default-validation | Tier 1 | Load balancer deletion protection validation |
| load-balancer-listener-default-validation | Tier 1 | Listener default action validation |
| load-balancer-apigw-integration-validation | Tier 1 | API Gateway integration validation |

### Compute

| Module | Tier | Description |
|--------|------|-------------|
| airflow | Tier 2 | Apache Airflow cluster with Auto Scaling |

### IAM

| Module | Tier | Description |
|--------|------|-------------|
| roles | Tier 1 | IAM roles with managed/inline policies |

### Storage

| Module | Tier | Description |
|--------|------|-------------|
| s3 | Tier 1 | S3 bucket with versioning, encryption, logging |

### Database

| Module | Tier | Description |
|--------|------|-------------|
| rds | Tier 1 | RDS database instances (PostgreSQL, MySQL, etc.) |

## Naming Convention

All resources follow the enterprise naming pattern:

```
{company}-{env}-{region_short}-{service}-{resource_type}-{index}
```

**Examples:**
- VPC: `acme-prod-aps1-core-vpc`
- ALB: `acme-prod-aps1-core-alb`
- Subnet: `acme-prod-aps1-core-subnet-pub-01`

**Region Codes:** aps1 (ap-south-1), use1 (us-east-1), euw1 (eu-west-1)
**Environment Codes:** dev, stg, prod, dr

## Module Versioning

Modules are versioned independently using Git tags:

```bash
# Tag a new module version
git tag modules/vpc/v1.0.0
git push origin modules/vpc/v1.0.0

# Reference in terraform-aws-infra
source = "../../modules/networking/vpc"  # Latest from same commit
```

## Module Development Checklist

When creating a new module, ensure:

- [ ] Created in `modules/{category}/{module_name}/`
- [ ] All 5 required files present
- [ ] No hardcoded account IDs, ARNs, or region names
- [ ] All configurable values are typed variables with descriptions
- [ ] `versions.tf` pins: Terraform >= 1.7.0, < 2.0.0 and aws ~> 5.40
- [ ] README.md documents inputs, outputs, and usage examples
- [ ] Validation blocks for complex variables
- [ ] No Tier 1 module references other modules
- [ ] Tested with terraform validate and terraform plan

## Documentation

See individual module README.md files for:
- Detailed input/output specifications
- Usage examples with terraform code
- Prerequisites and requirements
- Best practices and limitations

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
- AWS Account with appropriate IAM permissions
- Git (for versioning)

## Directory Structure

```
terraform-aws-modules/
├── modules/
│   ├── networking/
│   │   ├── alb/
│   │   │   ├── main.tf
│   │   │   ├── variables.tf
│   │   │   ├── outputs.tf
│   │   │   ├── versions.tf
│   │   │   └── README.md
│   │   ├── alb-listener/
│   │   ├── alb-listener-rules/
│   │   └── vpc/
│   └── security/
│       └── alb-validation/
└── README.md (this file)
```

## Contributing

### Module Addition Process

1. Create branch: `feature/module-{name}`
2. Create module following structure above
3. Add to README.md documentation
4. Submit PR with:
   - 2+ approvals from infra-team
   - Passing terraform validate
   - Example usage in PR description
5. Tag on merge: `git tag modules/{name}/v1.0.0`
6. Update terraform-aws-infra to consume new module

## Related Repositories

- **terraform-aws-infra** - Deployment layer consuming these modules
- Enterprise Terraform Strategy Review - Strategic documentation

## Support

For questions or issues:
1. Check module README.md
2. Review example usage in terraform-aws-infra
3. Contact platform-team

---

**Last Updated:** 2026-04-20  
**Enterprise Standard:** Enterprise Terraform Strategy Review  
**Maintained By:** platform-team
