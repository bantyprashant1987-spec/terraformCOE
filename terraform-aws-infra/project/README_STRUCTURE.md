# 📁 Project Structure Guide - Easy to Navigate!

## 🎯 Overview

The infrastructure code is now **organized into smaller, logical files** for easy navigation and modification by end users.

---

## 📂 File Structure

```
terraform-aws-infra/project/
├── 📄 main.tf              ← Start here! (minimal entry point)
├── 📄 locals.tf            ← Naming conventions
├── 📄 vpc.tf               ← VPC and networking setup
├── 📄 alb.tf               ← Application Load Balancer
├── 📄 airflow.tf           ⭐ Airflow + ALB Mapping (new!)
├── 📄 variables.tf         ← Define all parameters
├── 📄 outputs.tf           ← Output resource details
├── 📄 versions.tf          ← Provider configuration
├── 📄 dev.tfvars           ← Development parameters
├── 📄 staging.tfvars       ← Staging parameters
├── 📄 prod.tfvars          ← Production parameters
├── 📁 scripts/
│   └── airflow_setup.sh    ← Airflow installation script
└── 📄 README.md            ← This file!
```

---

## 📖 File-by-File Guide

### 🔵 **main.tf** (START HERE!)
**What it is:** Minimal entry point with documentation

**What to do:** 
- Read the comments for high-level architecture
- Don't modify code here (it's read-only for end users)
- Use this to understand what each file does

**What to modify:** Nothing! This is for reference only.

---

### 🔵 **locals.tf** (Naming Conventions)
**What it is:** Calculates region codes and creates naming patterns

**Key variables:**
- `region_code` → Maps regions to short codes (ap-south-1 → aps1)
- `name_prefix` → Generates names like `acme-dev-aps1-vpc`

**What to modify:** 
- Only if you want to change the naming pattern
- For most users: Leave it as-is

**Example output:**
```
name_prefix = "acme-dev-aps1"  ← used for all resource names
```

---

### 🔵 **vpc.tf** (VPC & Networking)
**What it is:** Creates VPC, subnets, Internet Gateway, NAT Gateway

**Creates:**
- VPC with configurable CIDR
- Public subnets (for ALB)
- Private subnets (for Airflow)
- NAT Gateway (for private subnet internet access)

**What to modify:** Nothing! Change parameters in dev.tfvars instead.

**Parameters to set in dev.tfvars:**
```hcl
vpc_cidr_block = "10.0.0.0/16"
public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
enable_nat_gateway = true
```

---

### 🔵 **alb.tf** (Application Load Balancer)
**What it is:** Creates public-facing load balancer with listeners

**Creates:**
- ALB in public subnets
- Security group (allows ports 80/443 from internet)
- HTTP listener (redirects to HTTPS)
- HTTPS listener (requires ACM certificate)

**Architecture:**
```
Internet
  ↓
ALB (Public Subnet, port 80/443)
  ↓
Listener Rules
  ↓
Target Groups
```

**What to modify:** Change in dev.tfvars:
```hcl
enable_alb = true/false
alb_internal = false  # public, true = private
acm_certificate_arn = "arn:aws:acm:..." # for HTTPS
```

---

### 🟢 **airflow.tf** (NEW! - Airflow + ALB Mapping)
**What it is:** Creates Airflow instances in private subnets and maps them to ALB

**Creates:**
- Airflow EC2 instances (in private subnets)
- Security group (allows traffic ONLY from ALB)
- Target group (routes ALB traffic to Airflow on port 8080)
- Listener rules (HTTP/HTTPS → Airflow target group)
- IAM role for instances

**Key feature:** Maps public ALB to private Airflow!

**Architecture (THE MAGIC!):**
```
Internet Users
    ↓
ALB (Public, port 80)
    ↓
Listener Rule
    ↓
Target Group "airflow"
    ↓ (maps port 80 → 8080)
Airflow Instances (Private, port 8080)
    ↓ (security group: ALB only!)
    ✅ NOT accessible from internet directly!
```

**What to modify:** Change in dev.tfvars:
```hcl
enable_airflow = true           # Turn on/off
airflow_instance_count = 2      # How many instances
airflow_instance_type = "t3.medium"
airflow_port = 8080
```

**Key mappings in code:**
- **Line 47-49:** Security group restricts access to ALB only
- **Line 57-91:** Target group routes to Airflow
- **Line 93-110:** Listener rules connect ALB to target group
- **Line 140-144:** Register instances to target group (THE MAPPING!)

---

### 🔵 **variables.tf** (Define Parameters)
**What it is:** Defines all input variables with validation

**What to modify:** Add new variables here when adding features:
```hcl
variable "my_new_parameter" {
  description = "What this does"
  type        = string
  default     = "value"
  validation {
    condition     = # validation rule
    error_message = "Error message"
  }
}
```

---

### 🔵 **outputs.tf** (Resource Details)
**What it is:** Outputs resource IDs, DNS names, IPs after deployment

**Key Airflow outputs:**
```hcl
output "airflow_access_url"      # URL to access Airflow
output "airflow_instance_ips"    # Private IPs of instances
output "airflow_target_group_arn"# For adding more rules
```

**What to modify:** Add new outputs when adding features:
```hcl
output "my_resource_id" {
  value = aws_resource.name.id
}
```

---

### 🔵 **versions.tf** (Provider Config)
**What it is:** Sets Terraform and AWS provider versions

**What to modify:** Only if you need different versions:
```hcl
required_version = ">= 1.7.0"
required_providers {
  aws = "~> 5.40"
}
```

---

### 🔵 **dev.tfvars** (Development Parameters)
**What it is:** ALL the values you need to change!

**What to modify:** This is the MAIN file to edit!

**Examples:**
```hcl
# Change environment
environment = "dev"  → "staging", "prod"

# Change region
aws_region = "ap-south-1"  → "us-east-1", "eu-west-1"

# Enable/disable features
enable_alb = true
enable_airflow = true

# Instance configuration
airflow_instance_count = 2
airflow_instance_type = "t3.medium"
```

---

### 🔵 **staging.tfvars & prod.tfvars**
**What it is:** Same as dev.tfvars but for different environments

**Differences:**
```
dev.tfvars:   Small VPC, 1-2 instances, no protection
staging.tfvars: Medium VPC, HA setup
prod.tfvars:  Large VPC, HA, deletion protection enabled
```

---

### 🔵 **scripts/airflow_setup.sh**
**What it is:** Auto-runs on EC2 instance startup

**Does:**
- Installs Python and Airflow
- Creates admin user (admin/admin)
- Starts Airflow webserver on port 8080
- Creates systemd service for auto-restart

**What to modify:** Change if you need different Airflow version or settings

---

## 🚀 Quick Start - End User Workflow

### 1️⃣ View Architecture
```bash
cat main.tf        # Read the architecture description
```

### 2️⃣ Modify Parameters
```bash
# Edit development parameters
vim dev.tfvars

# Make changes:
enable_airflow = true
airflow_instance_count = 3
```

### 3️⃣ Preview Changes
```bash
cd terraform-aws-infra/project
terraform plan -var-file="dev.tfvars"
# See what will be created
```

### 4️⃣ Deploy
```bash
terraform apply -var-file="dev.tfvars"
# Creates VPC + ALB + Airflow
```

### 5️⃣ View Outputs
```bash
terraform output
# Shows:
# - airflow_access_url: http://alb-dns:80
# - airflow_instance_ips: [10.0.10.5, 10.0.10.6]
```

### 6️⃣ Access Airflow
```bash
# Open in browser
http://your-alb-dns-name

# Login: admin / admin
```

---

## 🔄 Common Tasks

### Add a new Airflow instance
```bash
# Edit dev.tfvars
airflow_instance_count = 2  →  3

# Deploy
terraform apply -var-file="dev.tfvars"
```

### Change Airflow instance type
```bash
# Edit dev.tfvars
airflow_instance_type = "t3.medium"  →  "t3.large"

# Deploy
terraform apply -var-file="dev.tfvars"
```

### Disable Airflow
```bash
# Edit dev.tfvars
enable_airflow = true  →  false

# Deploy
terraform apply -var-file="dev.tfvars"
```

### Add a new service (e.g., RDS)
```bash
# 1. Create rds.tf with module definition
# 2. Add variables to variables.tf
# 3. Add values to dev.tfvars
# 4. Run: terraform plan / apply
```

---

## 🎯 Key Concepts

### Naming Pattern
```
{project}-{environment}-{region_code}-{service}
acme-dev-aps1-vpc
acme-dev-aps1-alb
acme-dev-aps1-airflow-1
```

### File Organization Benefits
```
❌ OLD: One huge main.tf (300+ lines)
   - Hard to find what you're looking for
   - Scary to modify
   - Unclear what each part does

✅ NEW: Separate logical files (50-100 lines each)
   - Easy to navigate
   - Safe to modify
   - Clear purpose
   - End user friendly!
```

### ALB → Airflow Mapping
```
See: airflow.tf lines 140-144
Resource: aws_lb_target_group_attachment

This connects the public ALB to private Airflow instances!
Without this, ALB wouldn't know where to send traffic.
```

---

## 📝 Adding Your Own Module

### Example: Add S3 Bucket

**Step 1:** Create s3.tf
```hcl
resource "aws_s3_bucket" "data" {
  bucket = "${local.name_prefix}-data"
  tags   = var.common_tags
}
```

**Step 2:** Add to variables.tf
```hcl
variable "s3_enable_versioning" {
  type    = bool
  default = true
}
```

**Step 3:** Add to dev.tfvars
```hcl
s3_enable_versioning = true
```

**Step 4:** Deploy
```bash
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

---

## 🆘 Troubleshooting

### "Error: Missing resource X"
- Check if it's enabled in dev.tfvars (enable_X = true)
- Run `terraform plan` first to see what will be created

### "Error in airflow.tf"
- Check variables are defined in variables.tf
- Check values exist in dev.tfvars
- Run `terraform validate`

### "ALB not routing to Airflow"
- Check `airflow.tf` line 140-144 (target group attachment)
- Check security groups (airflow SG should allow ALB)
- Check `enable_airflow = true` in dev.tfvars

---

## 📚 File Reference

| File | Purpose | Lines | Who modifies |
|------|---------|-------|-------------|
| main.tf | Entry point | ~120 | Nobody (read-only) |
| locals.tf | Naming | ~20 | Rarely |
| vpc.tf | VPC | ~45 | Never (use tfvars) |
| alb.tf | Load Balancer | ~150 | Never (use tfvars) |
| airflow.tf | Airflow + Mapping | ~200 | Never (use tfvars) |
| variables.tf | Parameters | ~180 | When adding features |
| outputs.tf | Results | ~120 | When adding features |
| versions.tf | Providers | ~30 | Rarely |
| dev.tfvars | Values | ~40 | **ALWAYS** |
| staging.tfvars | Values | ~40 | When needed |
| prod.tfvars | Values | ~40 | When deploying |

---

## ✅ End User Checklist

- [ ] Read main.tf for architecture overview
- [ ] Edit dev.tfvars with your parameters
- [ ] Run `terraform plan -var-file="dev.tfvars"`
- [ ] Review the plan output
- [ ] Run `terraform apply -var-file="dev.tfvars"`
- [ ] Wait for creation (~10 minutes)
- [ ] Run `terraform output` to get URLs and IPs
- [ ] Access Airflow via browser
- [ ] Test the deployment
- [ ] Document any changes made

---

**You're ready to deploy infrastructure!** 🚀
