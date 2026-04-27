# Terraform Infrastructure - Standard COE Approach

This is the **reusable infrastructure code** using the **standard enterprise Terraform approach**: parameters passed via `.tfvars` files.

## 📋 Overview

```
Single main.tf (reusable infrastructure code)
    ↓
Reads parameters from .tfvars file
    ↓
Creates VPC, ALB, and other resources
    ↓
Calls modules from ../../terraform-aws-modules/
```

**Key Principle:** Same code, different `.tfvars` files for different environments/projects.

---

## 🗂️ Project Structure

```
project/
├── main.tf                      # Reusable infrastructure code (NEVER changes)
├── variables.tf                 # Parameter definitions
├── outputs.tf                   # Infrastructure outputs
├── versions.tf                  # Provider & Terraform version
├── terraform.tfvars             # Default parameters (can be used as backup)
│
├── dev.tfvars                   # Development environment parameters
├── staging.tfvars               # Staging environment parameters
├── prod.tfvars                  # Production environment parameters (ap-south-1)
├── prod-use1.tfvars             # Production environment parameters (us-east-1)
├── prod-euw1.tfvars             # Production environment parameters (eu-west-1)
├── dr.tfvars                    # Disaster recovery environment
│
├── client-techcorp-prod.tfvars  # Different company example
│
└── README.md                    # This file
```

---

## 🚀 Standard Workflow

### 1. Initialize Terraform

```bash
terraform init
```

This initializes Terraform and downloads the modules.

### 2. Plan Infrastructure

```bash
# Plan for development
terraform plan -var-file="dev.tfvars"

# Plan for production
terraform plan -var-file="prod.tfvars"

# Plan for different region
terraform plan -var-file="prod-use1.tfvars"

# Plan for different company
terraform plan -var-file="client-techcorp-prod.tfvars"
```

### 3. Apply Infrastructure

```bash
# Deploy development
terraform apply -var-file="dev.tfvars"

# Deploy production
terraform apply -var-file="prod.tfvars"

# Deploy production in different region
terraform apply -var-file="prod-use1.tfvars"

# Deploy for different company
terraform apply -var-file="client-techcorp-prod.tfvars"
```

### 4. Get Outputs

```bash
terraform output
```

---

## 📝 Available .tfvars Files

### Development (`dev.tfvars`)
- **Environment:** dev
- **Region:** ap-south-1 (Mumbai)
- **VPC CIDR:** 10.0.0.0/16
- **Flow Logs:** Disabled
- **Purpose:** Development/testing

**Deploy:**
```bash
terraform apply -var-file="dev.tfvars"
```

### Staging (`staging.tfvars`)
- **Environment:** stg
- **Region:** ap-south-1 (Mumbai)
- **VPC CIDR:** 10.1.0.0/16
- **Flow Logs:** Enabled
- **Purpose:** Pre-production testing

**Deploy:**
```bash
terraform apply -var-file="staging.tfvars"
```

### Production - Mumbai (`prod.tfvars`)
- **Environment:** prod
- **Region:** ap-south-1 (Mumbai)
- **VPC CIDR:** 10.2.0.0/16
- **Flow Logs:** Enabled
- **Purpose:** Production in Asia-Pacific

**Deploy:**
```bash
terraform apply -var-file="prod.tfvars"
```

### Production - US East (`prod-use1.tfvars`)
- **Environment:** prod
- **Region:** us-east-1 (Virginia)
- **VPC CIDR:** 10.20.0.0/16
- **Flow Logs:** Enabled
- **Purpose:** Production in US region

**Deploy:**
```bash
terraform apply -var-file="prod-use1.tfvars"
```

### Production - EU West (`prod-euw1.tfvars`)
- **Environment:** prod
- **Region:** eu-west-1 (Ireland)
- **VPC CIDR:** 10.21.0.0/16
- **Flow Logs:** Enabled
- **Purpose:** Production in Europe

**Deploy:**
```bash
terraform apply -var-file="prod-euw1.tfvars"
```

### Disaster Recovery (`dr.tfvars`)
- **Environment:** dr
- **Region:** us-east-1 (Virginia)
- **VPC CIDR:** 10.3.0.0/16
- **Flow Logs:** Enabled
- **Purpose:** Backup/disaster recovery

**Deploy:**
```bash
terraform apply -var-file="dr.tfvars"
```

### Different Company (`client-techcorp-prod.tfvars`)
- **Project:** techcorp
- **Environment:** prod
- **Region:** ap-south-1 (Mumbai)
- **VPC CIDR:** 172.16.0.0/16
- **Purpose:** Different company/client using same main.tf

**Deploy:**
```bash
terraform apply -var-file="client-techcorp-prod.tfvars"
```

---

## 🎯 Common Workflows

### Deploy to Multiple Environments

```bash
# All environments use same main.tf
terraform apply -var-file="dev.tfvars"
terraform apply -var-file="staging.tfvars"
terraform apply -var-file="prod.tfvars"
```

### Deploy to Multiple Regions

```bash
# Same environment, different regions
terraform apply -var-file="prod.tfvars"          # ap-south-1
terraform apply -var-file="prod-use1.tfvars"     # us-east-1
terraform apply -var-file="prod-euw1.tfvars"     # eu-west-1
```

### Deploy for Multiple Clients

```bash
# Same main.tf, different clients
terraform apply -var-file="prod.tfvars"                    # Acme
terraform apply -var-file="client-techcorp-prod.tfvars"   # TechCorp
```

---

## 📊 What Gets Deployed

Each deployment creates:

✅ **VPC**
- Configurable CIDR block
- Public subnets (with IGW)
- Private subnets (with NAT Gateway)
- Multi-AZ setup (automatic)
- Route tables and routes
- VPC Flow Logs (configurable)

✅ **Application Load Balancer**
- HTTP listener (redirects to HTTPS)
- HTTPS listener (optional, requires ACM certificate)
- Security groups
- Cross-zone load balancing

✅ **Networking**
- Internet Gateway
- NAT Gateway (for private subnets)
- Route tables

✅ **Resource Naming** (automatic)
- Format: `{project}-{environment}-{region_code}-{service}`
- Examples:
  - `acme-dev-aps1-vpc` (development)
  - `acme-prod-use1-vpc` (production in US)
  - `techcorp-prod-aps1-vpc` (different company)

✅ **S3 State Backend** (auto-generated)
- Bucket: `{project}-tfstate-{environment}-{region_code}`
- Examples:
  - `acme-tfstate-dev-aps1`
  - `acme-tfstate-prod-use1`
  - `techcorp-tfstate-prod-aps1`

✅ **Tagging** (automatic)
- All resources tagged with environment, project, etc.
- Tags from `.tfvars` file

---

## 🔧 Creating a New Environment

### Step 1: Copy an Existing .tfvars File

```bash
cp prod.tfvars prod-apne1.tfvars
```

### Step 2: Edit the New File

```bash
# Edit prod-apne1.tfvars
# Change:
# - environment, region, vpc_cidr, subnet ranges, tags
```

### Step 3: Deploy

```bash
terraform apply -var-file="prod-apne1.tfvars"
```

**That's it!** No code changes. Just new .tfvars file.

---

## 📋 How Teams Create Infrastructure

### Scenario: Team-A wants VPC

```bash
cd terraform-aws-infra/project

# Option 1: Use existing environment
terraform apply -var-file="dev.tfvars"

# Option 2: Create custom .tfvars for team-a
cp dev.tfvars team-a-dev.tfvars
# Edit team-a-dev.tfvars (change CIDR, tags, etc)
terraform apply -var-file="team-a-dev.tfvars"
```

### Scenario: Team-B wants VPC in EU

```bash
cd terraform-aws-infra/project

# Create new .tfvars for team-b in EU
cp prod-euw1.tfvars team-b-prod-euw1.tfvars
# Edit team-b-prod-euw1.tfvars
terraform apply -var-file="team-b-prod-euw1.tfvars"
```

**Key Point:** Teams don't copy modules. They:
- Use same `main.tf`
- Create new `.tfvars` files
- Terraform calls modules from central library automatically

---

## 🔄 Module Reusability

### Central Module Library

All teams reference: `../../terraform-aws-modules/`

```
terraform-aws-modules/
├── modules/networking/vpc/        ← Team-A uses
├── modules/networking/alb/        ← Team-B uses
├── modules/storage/s3/            ← Team-A uses
├── modules/compute/airflow/       ← Team-B uses
└── ...
```

### No Copy, Only Reference

```
terraform-aws-infra/project/main.tf
  ├─ module "vpc" { source = "../../terraform-aws-modules/modules/networking/vpc" }
  ├─ module "alb" { source = "../../terraform-aws-modules/modules/networking/alb" }
  └─ ...
```

**All teams use the same modules.** Changes to central library benefit everyone.

---

## 🔐 State Management

### Backend Configuration

State is stored in S3 automatically:

```
Bucket: {project}-tfstate-{environment}-{region_code}
Key: terraform.tfstate
```

Examples:
- `acme-tfstate-dev-aps1/terraform.tfstate` (Development)
- `acme-tfstate-prod-use1/terraform.tfstate` (Production in US)
- `techcorp-tfstate-prod-aps1/terraform.tfstate` (Different company)

### DynamoDB Locking

Prevents concurrent modifications:
- Table: `terraform-lock`
- Prevents multiple simultaneous applies

---

## 🚀 Advanced: Custom .tfvars

Create custom `.tfvars` for your needs:

```bash
# Example: Custom network CIDR
cp prod.tfvars custom-network.tfvars

# Edit custom-network.tfvars:
# project_name = "myproject"
# vpc_cidr_block = "172.31.0.0/16"
# public_subnet_cidrs = ["172.31.1.0/24", "172.31.2.0/24"]
# private_subnet_cidrs = ["172.31.10.0/24", "172.31.11.0/24"]

terraform apply -var-file="custom-network.tfvars"
```

---

## 📊 Comparison: Single Code, Multiple Deployments

```
Same main.tf handles:

1. dev.tfvars           → acme-dev-aps1-vpc (dev in Mumbai)
2. prod.tfvars          → acme-prod-aps1-vpc (prod in Mumbai)
3. prod-use1.tfvars     → acme-prod-use1-vpc (prod in US)
4. prod-euw1.tfvars     → acme-prod-euw1-vpc (prod in EU)
5. dr.tfvars            → acme-dr-use1-vpc (DR in US)
6. client-techcorp...   → techcorp-prod-aps1-vpc (different company)

Zero code changes. Parameters only.
```

---

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| **"Module not found"** | Ensure you're in project/ folder |
| **"Invalid CIDR"** | Check `.tfvars` file - CIDR syntax |
| **"State locked"** | Another deployment in progress; wait or unlock |
| **"Permission denied"** | Check AWS credentials and IAM permissions |
| **"Subnet count mismatch"** | Ensure min 2 public + 2 private subnets in `.tfvars` |

---

## ✅ Summary

**Standard COE Approach:**
1. ✅ One `main.tf` (reusable code)
2. ✅ Multiple `.tfvars` files (parameters)
3. ✅ `terraform init` once
4. ✅ `terraform apply -var-file="env.tfvars"` to deploy
5. ✅ All teams reference same modules
6. ✅ No code duplication
7. ✅ Easy to manage and scale

**How Teams Use It:**
- Copy appropriate `.tfvars` file
- Modify parameters (region, CIDR, tags)
- Run `terraform apply -var-file="your-env.tfvars"`
- Infrastructure created with modules from central library

---

## 📚 Next Steps

1. **Configure AWS credentials:**
   ```bash
   aws configure
   ```

2. **Initialize Terraform:**
   ```bash
   terraform init
   ```

3. **Plan deployment:**
   ```bash
   terraform plan -var-file="dev.tfvars"
   ```

4. **Deploy:**
   ```bash
   terraform apply -var-file="dev.tfvars"
   ```

5. **Get outputs:**
   ```bash
   terraform output
   ```

---

**That's the standard enterprise Terraform approach!** 🚀
