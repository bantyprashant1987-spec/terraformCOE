# 🎯 End User Guide - Deploy Infrastructure in Minutes

> **Audience:** DevOps engineers, operations teams, infrastructure administrators who deploy infrastructure but don't need to modify code.


**What happens automatically:**
- ✅ VPC created with subnets
- ✅ Load balancer configured
- ✅ Networking and security set up
- ✅ Auto-naming: `acme-prod-aps1-vpc` (no manual naming!)
- ✅ Auto-tagging: All resources tagged (Project, Environment, ManagedBy)

**What you need to know:**
- ✅ Which `.tfvars` file to use (we did the hard part)
- ✅ TWO terraform commands
- ✅ Where to find your resource IDs and DNS names

---

## 📁 Choose Your Environment

All `.tfvars` files are **pre-configured and tested**. Just pick the right one:

### Environment Selection Guide

```
┌─────────────────────────────────────────────────────────────────┐
│            WHEN TO USE WHICH .tfvars FILE                       │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  🟢 dev.tfvars                                                  │
│  ├─► When: Building & testing new infrastructure              │
│  ├─► Where: ap-south-1 (Mumbai)                               │
│  ├─► VPC: 10.0.0.0/16 (small)                                 │
│  ├─► Speed: ⚡ Fast (good for experimentation)                │
│  └─► Cost: 💰 Low (minimal resources)                         │
│                                                                  │
│  🟡 staging.tfvars                                              │
│  ├─► When: Pre-production testing before going live           │
│  ├─► Where: ap-south-1 (Mumbai)                               │
│  ├─► VPC: 10.1.0.0/16 (medium)                                │
│  ├─► Speed: ⚡ Medium                                          │
│  └─► Cost: 💰 Medium                                           │
│                                                                  │
│  🔴 prod.tfvars (Asia-Pacific)                                  │
│  ├─► When: Production deployment (PRIMARY region)            │
│  ├─► Where: ap-south-1 (Mumbai)                               │
│  ├─► VPC: 10.2.0.0/16 (large)                                 │
│  ├─► Speed: ⚡ Critical (with deletion protection)            │
│  └─► Cost: 💰💰💰 High (production-grade)                    │
│                                                                  │
│  🔴 prod-use1.tfvars (USA - High Availability)                  │
│  ├─► When: HA across multiple regions                         │
│  ├─► Where: us-east-1 (Virginia)                              │
│  ├─► VPC: 10.20.0.0/16 (large)                                │
│  ├─► Speed: ⚡ Critical                                        │
│  └─► Cost: 💰💰💰 High                                        │
│                                                                  │
│  🔴 prod-euw1.tfvars (Europe - HA & Compliance)                 │
│  ├─► When: EU compliance required (GDPR)                      │
│  ├─► Where: eu-west-1 (Ireland)                               │
│  ├─► VPC: 10.21.0.0/16 (large)                                │
│  ├─► Speed: ⚡ Critical                                        │
│  └─► Cost: 💰💰💰 High                                        │
│                                                                  │
│  🟣 dr.tfvars (Disaster Recovery)                               │
│  ├─► When: Setting up warm standby (failover)                 │
│  ├─► Where: us-east-1 (Virginia)                              │
│  ├─► VPC: 10.3.0.0/16 (medium)                                │
│  ├─► Speed: ⚡ Warm standby (lower cost than prod)           │
│  └─► Cost: 💰💰 Medium                                        │
│                                                                  │
│  🔷 client-techcorp-prod.tfvars (Multi-tenant)                  │
│  ├─► When: Different client/project infrastructure           │
│  ├─► Where: ap-south-1 (Mumbai)                               │
│  ├─► VPC: 10.50.0.0/16 (isolated per client)                 │
│  ├─► Speed: ⚡ Production                                      │
│  └─► Cost: 💰💰💰 Per-client billing                         │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

**Quick Reference Table:**

| File | Use | Region | VPC | When |
|------|-----|--------|-----|------|
| **dev.tfvars** | Development | ap-south-1 | 10.0.0.0/16 | Testing |
| **staging.tfvars** | Pre-production | ap-south-1 | 10.1.0.0/16 | Before release |
| **prod.tfvars** | Production (Asia) | ap-south-1 | 10.2.0.0/16 | Live users |
| **prod-use1.tfvars** | Production (USA) | us-east-1 | 10.20.0.0/16 | HA/US users |
| **prod-euw1.tfvars** | Production (EU) | eu-west-1 | 10.21.0.0/16 | EU users/GDPR |
| **dr.tfvars** | Disaster Recovery | us-east-1 | 10.3.0.0/16 | Failover |
| **client-*.tfvars** | Multi-tenant | ap-south-1 | 10.50+/16 | Per client |

---

## 📁 Files You Need

All pre-configured `.tfvars` files are ready for you:

```
terraform-aws-infra/project/
├── dev.tfvars                      ← Development (ready to use)
├── staging.tfvars                  ← Staging (ready to use)
├── prod.tfvars                     ← Production Mumbai (ready to use)
├── prod-use1.tfvars                ← Production US (ready to use)
├── prod-euw1.tfvars                ← Production EU (ready to use)
├── dr.tfvars                       ← Disaster Recovery (ready to use)
├── client-techcorp-prod.tfvars     ← Multi-tenant example
└── main.tf                         (Don't touch - infrastructure code)
```

**No code changes needed. Just pick a file.**

---

## 🚀 Deployment in 2 Steps (< 5 Minutes)

### Deployment Flowchart

```
START
  │
  ▼
┌──────────────────────────────────┐
│  Choose Environment              │
├──────────────────────────────────┤
│ Which tfvars file?               │
│ ├── dev.tfvars                   │
│ ├── staging.tfvars               │
│ ├── prod.tfvars                  │
│ ├── prod-use1.tfvars             │
│ └── etc...                       │
└──────────────────────────────────┘
  │
  ▼
┌──────────────────────────────────┐
│  STEP 1: Initialize (1st time)   │
├──────────────────────────────────┤
│ $ cd terraform-aws-infra/project │
│ $ terraform init                 │
│                                  │
│ ⏱️  Time: < 1 minute            │
│ ⚙️  Downloads: Providers & mods  │
│ (only needed on first run)       │
└──────────────────────────────────┘
  │
  ▼
┌──────────────────────────────────────────────────────────┐
│  STEP 2: Deploy Infrastructure                           │
├──────────────────────────────────────────────────────────┤
│ $ terraform apply -var-file="prod.tfvars"               │
│                                                           │
│ This will:                                               │
│  1. Read prod.tfvars (your configuration)               │
│  2. Create VPC (10.2.0.0/16) ✓                          │
│  3. Create Subnets (public + private) ✓                 │
│  4. Create Load Balancer ✓                              │
│  5. Create Security Groups ✓                            │
│  6. Create NAT Gateway ✓                                │
│  7. Auto-name everything ✓                              │
│  8. Auto-tag everything ✓                               │
│  9. Store state in S3 ✓                                 │
│                                                           │
│ ⏱️  Time: < 5 minutes                                  │
│ 📊 Resources created: ~20 AWS objects                  │
│ 💾 State file: terraform.tfstate (in S3)               │
└──────────────────────────────────────────────────────────┘
  │
  ▼
┌──────────────────────────────────────────────────────────┐
│  View Your Resources                                     │
├──────────────────────────────────────────────────────────┤
│ $ terraform output                                       │
│                                                           │
│ Shows:                                                   │
│  • VPC ID                                               │
│  • Subnet IDs                                           │
│  • Load Balancer DNS name                               │
│  • Deployment metadata                                  │
└──────────────────────────────────────────────────────────┘
  │
  ▼
✅ DONE! Infrastructure is LIVE and READY!
```

---

### Step-by-Step Instructions

#### Step 1: Navigate & Initialize

```bash
# Go to project folder
cd terraform-aws-infra/project

# Initialize (first time ONLY)
terraform init
```

**First time only:** Downloads AWS provider and modules
**Next time:** Skip this step

#### Step 2: Deploy Your Environment

**Choose ONE command based on your environment:**

```bash
# 🟢 DEVELOPMENT
terraform apply -var-file="dev.tfvars"

# 🟡 STAGING
terraform apply -var-file="staging.tfvars"

# 🔴 PRODUCTION (Asia-Pacific)
terraform apply -var-file="prod.tfvars"

# 🔴 PRODUCTION (US - HA)
terraform apply -var-file="prod-use1.tfvars"

# 🔴 PRODUCTION (Europe - HA)
terraform apply -var-file="prod-euw1.tfvars"

# 🟣 DISASTER RECOVERY
terraform apply -var-file="dr.tfvars"
```

**Terraform will show you what will be created:**
- Review the 📋 plan (shows ~20 resources)
- Type `yes` to confirm
- ⏳ Wait 3-5 minutes
- ✅ Done!

#### Step 3: Get Your Outputs

```bash
# See everything that was created
terraform output

# Expected output:
# vpc_id = "vpc-0a1b2c3d..."
# vpc_cidr_block = "10.2.0.0/16"
# public_subnet_ids = ["subnet-1a", "subnet-2b"]
# alb_dns_name = "acme-prod-aps1-alb-123456.ap-south-1.elb.amazonaws.com"
# deployment_info = {...}
```

---

## 📊 What Gets Created

### Visual Diagram

```
You run: terraform apply -var-file="prod.tfvars"
         │
         ▼
    Terraform reads prod.tfvars:
    ├── project_name: acme
    ├── environment: prod
    ├── aws_region: ap-south-1
    ├── vpc_cidr_block: 10.2.0.0/16
    └── enable_alb: true
         │
         ▼
    Infrastructure Created:
    
    AWS Account
    └── ap-south-1 (Mumbai)
        └── acme-prod-aps1-vpc (VPC)
            ├── 🌐 VPC CIDR: 10.2.0.0/16
            │
            ├── 🟢 PUBLIC SUBNETS
            │   ├── acme-prod-aps1-pub-1a (10.2.1.0/24)
            │   └── acme-prod-aps1-pub-1b (10.2.2.0/24)
            │       └── Internet Gateway ↔️ Internet
            │
            ├── 🔵 PRIVATE SUBNETS
            │   ├── acme-prod-aps1-pri-1a (10.2.10.0/24)
            │   └── acme-prod-aps1-pri-1b (10.2.11.0/24)
            │       └── NAT Gateway → Internet (outbound only)
            │
            ├── ⚖️  LOAD BALANCER
            │   ├── Name: acme-prod-aps1-alb
            │   ├── Type: Application (Layer 7)
            │   ├── Location: Public subnets
            │   ├── DNS: acme-prod-aps1-alb-123.ap-south-1.elb.amazonaws.com
            │   └── Health Checks: Enabled
            │
            ├── 🔒 SECURITY GROUPS
            │   ├── ALB SG: 80/443 from Internet
            │   └── App SG: 8080 from ALB SG
            │
            └── 🏷️  AUTO-TAGS on ALL resources:
                ├── Project: acme
                ├── Environment: prod
                └── ManagedBy: Terraform
```

---

## 📋 Pre-Configured Environments

### 1️⃣ Development (`dev.tfvars`)

**Use for:** Development and testing

**What gets created:**
- VPC: 10.0.0.0/16 (small)
- Public subnets: 10.0.1.0/24, 10.0.2.0/24
- Private subnets: 10.0.10.0/24, 10.0.11.0/24
- Region: ap-south-1 (Mumbai)
- Project name: acme
- Environment tag: dev

**Visual:**
```
$ terraform apply -var-file="dev.tfvars"
    │
    ▼
Creates in ap-south-1:
    
acme-dev-aps1-vpc (10.0.0.0/16)
├── 🟢 Public Subnets (10.0.1.0/24, 10.0.2.0/24)
├── 🔵 Private Subnets (10.0.10.0/24, 10.0.11.0/24)
├── ⚖️  ALB + Health Checks
├── 🔒 Security Groups
├── 🌐 NAT Gateway
├── 🏷️  Auto-tags (Project=acme, Env=dev)
└── ✅ Ready to use in < 5 minutes
```

**Hard-coded values:**
```hcl
project_name = "acme"
environment = "dev"
aws_region = "ap-south-1"
vpc_cidr_block = "10.0.0.0/16"
enable_alb = true
enable_nat_gateway = true
```

**Deploy:**
```bash
terraform apply -var-file="dev.tfvars"
```

**Approx time:** ⏱️ 5-8 minutes

---

### 2️⃣ Staging (`staging.tfvars`)

**Use for:** Pre-production testing before release

**What gets created:**
- VPC: 10.1.0.0/16 (medium)
- Public subnets: 10.1.1.0/24, 10.1.2.0/24
- Private subnets: 10.1.10.0/24, 10.1.11.0/24
- Region: ap-south-1 (Mumbai)
- Environment tag: stg

**Visual:**
```
$ terraform apply -var-file="staging.tfvars"
    │
    ▼
Creates in ap-south-1:
    
acme-stg-aps1-vpc (10.1.0.0/16)
├── 🟢 Public Subnets (10.1.1.0/24, 10.1.2.0/24)
├── 🔵 Private Subnets (10.1.10.0/24, 10.1.11.0/24)
├── ⚖️  ALB with HTTPS support
├── 🔒 Production-grade Security
├── 🌐 NAT Gateway + Multi-AZ
├── 🏷️  Auto-tags (Project=acme, Env=stg)
└── ✅ Mirrors production configuration
```

**Hard-coded values:**
```
vpc_cidr_block = "10.1.0.0/16"
environment = "stg"
region = "ap-south-1"
```

**Deploy:**
```bash
terraform apply -var-file="staging.tfvars"
```

**Approx time:** ⏱️ 5-8 minutes

---

### 3️⃣ Production Mumbai (`prod.tfvars`)

**Use for:** 🔴 **LIVE PRODUCTION** in Asia-Pacific (ap-south-1)

**What gets created:**
- VPC: 10.2.0.0/16 (larger for production)
- Public subnets: 10.2.1.0/24, 10.2.2.0/24
- Private subnets: 10.2.10.0/24, 10.2.11.0/24
- Region: ap-south-1 (Mumbai)
- Environment tag: prod
- **Deletion Protection: ON** ⚠️

**Visual:**
```
$ terraform apply -var-file="prod.tfvars"
    │
    ▼
Creates in ap-south-1 (Mumbai):
    
acme-prod-aps1-vpc (10.2.0.0/16)
├── 🟢 Public Subnets (10.2.1.0/24, 10.2.2.0/24)
├── 🔵 Private Subnets (10.2.10.0/24, 10.2.11.0/24)
├── ⚖️  ALB (protected from deletion)
├── 🔒 Security Groups (production hardened)
├── 🌐 NAT Gateway (redundant, multi-AZ)
├── 📊 CloudWatch monitoring
├── 🏷️  Auto-tags (Project=acme, Env=prod)
└── ⚠️  LIVE USERS - Handle with care!

Resources: ~25 AWS objects
State: Stored in S3 with DynamoDB locking
```

**Hard-coded values:**
```hcl
project_name = "acme"
environment = "prod"
aws_region = "ap-south-1"
vpc_cidr_block = "10.2.0.0/16"
enable_alb = true
enable_nat_gateway = true
enable_deletion_protection = true
```

**Deploy:**
```bash
terraform apply -var-file="prod.tfvars"
```

**⚠️  IMPORTANT:** This is PRODUCTION! Double-check before typing 'yes'.

**Approx time:** ⏱️ 5-10 minutes (slower due to protection)

**Requirements before deploying:**
- ✅ You have production AWS account access
- ✅ Approval from team lead
- ✅ Backup/recovery plan in place

**What you'll see:**
- VPC: `acme-prod-aps1-vpc`
- ALB: `acme-prod-aps1-alb`
- DynamoDB lock table: `terraform-lock`
- S3 bucket: `acme-tfstate-prod-aps1`

**Note:** Deletion protection enabled. Must manually disable to destroy.

---

### 4️⃣ Production USA (`prod-use1.tfvars`) - High Availability

**Use for:** 🔴 **PRODUCTION** in USA (us-east-1)

**Why separate from prod.tfvars?**
- Different region = separate AWS infrastructure
- Disaster recovery & high availability
- Low-latency access for US users
- Independent state management

**What gets created:**
- VPC: 10.20.0.0/16 (separate range)
- Public subnets: 10.20.1.0/24, 10.20.2.0/24
- Private subnets: 10.20.10.0/24, 10.20.11.0/24
- Region: us-east-1 (Virginia)
- Environment tag: prod
- Deletion Protection: ON ⚠️

**Visual:**
```
$ terraform apply -var-file="prod-use1.tfvars"
    │
    ▼
Creates in us-east-1 (Virginia):
    
acme-prod-use1-vpc (10.20.0.0/16)
├── 🟢 Public Subnets (10.20.1.0/24, 10.20.2.0/24)
├── 🔵 Private Subnets (10.20.10.0/24, 10.20.11.0/24)
├── ⚖️  ALB (US users route here)
├── 🔒 Security Groups (production hardened)
├── 🌐 NAT Gateway (Multi-AZ redundant)
├── 🗺️  Region: us-east-1 (low latency for US)
├── 🏷️  Auto-tags (Project=acme, Env=prod, Region=use1)
└── ⚠️  LIVE USERS - Production grade
```

**Hard-coded values:**
```hcl
project_name = "acme"
environment = "prod"
aws_region = "us-east-1"    # Different from prod.tfvars!
vpc_cidr_block = "10.20.0.0/16"
enable_alb = true
enable_nat_gateway = true
enable_deletion_protection = true
```

**Deploy:**
```bash
terraform apply -var-file="prod-use1.tfvars"
```

**Result:** Now you have HA/DR setup:
- prod.tfvars: Mumbai (Primary)
- prod-use1.tfvars: USA (Secondary/Failover)

**Approx time:** ⏱️ 5-10 minutes

---

### 5️⃣ Production Europe (`prod-euw1.tfvars`) - GDPR Compliance

**Use for:** 🔴 **PRODUCTION** in Europe (eu-west-1)

**Why separate region?**
- GDPR compliance (data residency in EU)
- Low-latency access for European users
- EU-specific regulatory requirements
- Independent backup strategy

**What gets created:**
- VPC: 10.21.0.0/16 (separate range)
- Region: eu-west-1 (Ireland)
- Public subnets in 2 AZs
- Private subnets in 2 AZs
- ALB with HTTPS support
- Environment tag: prod
- Deletion Protection: ON ⚠️

**Visual:**
```
$ terraform apply -var-file="prod-euw1.tfvars"
    │
    ▼
Creates in eu-west-1 (Ireland) - GDPR COMPLIANT:
    
acme-prod-euw1-vpc (10.21.0.0/16)
├── 🟢 Public Subnets (10.21.1.0/24, 10.21.2.0/24)
├── 🔵 Private Subnets (10.21.10.0/24, 10.21.11.0/24)
├── ⚖️  ALB (EU users route here)
├── 🔒 Security Groups (EU standards)
├── 🌐 NAT Gateway (Multi-AZ EU)
├── 📋 GDPR Compliant (data stays in EU)
├── 🗺️  Region: eu-west-1 (low latency for EU)
├── 🏷️  Auto-tags (Project=acme, Env=prod, Region=euw1)
└── ⚠️  LIVE PRODUCTION - EU Compliance
```

**Hard-coded values:**
```hcl
project_name = "acme"
environment = "prod"
aws_region = "eu-west-1"    # EU region for GDPR
vpc_cidr_block = "10.21.0.0/16"
enable_alb = true
enable_nat_gateway = true
enable_deletion_protection = true
```

**Deploy:**
```bash
terraform apply -var-file="prod-euw1.tfvars"
```

**Now you have 3-region HA/DR/Compliance setup:**
- prod.tfvars: Mumbai (Primary)
- prod-use1.tfvars: USA (Secondary)
- prod-euw1.tfvars: Europe (GDPR)

**Approx time:** ⏱️ 5-10 minutes

---

### 6️⃣ Disaster Recovery (`dr.tfvars`)

**Use for:** Backup infrastructure for disaster scenarios

**What gets created:**
- VPC: 10.3.0.0/16
- Region: us-east-1 (Virginia)
- Environment tag: dr

**Hard-coded values:**
```
vpc_cidr_block = "10.3.0.0/16"
environment = "dr"
region = "us-east-1"
```

**Deploy:**
```bash
terraform apply -var-file="dr.tfvars"
```

---

## 🎮 Common Commands (Copy & Paste)

### Plan Before Applying

See what will be created **without** actually creating it:

```bash
# For development
terraform plan -var-file="dev.tfvars"

# For production
terraform plan -var-file="prod.tfvars"
```

**Use this to:** Review what will be created before confirmation

### Apply (Actually Create)

```bash
# Development
terraform apply -var-file="dev.tfvars"

# Staging
terraform apply -var-file="staging.tfvars"

# Production
terraform apply -var-file="prod.tfvars"
```

**Terraform will:**
1. Show what will be created
2. Ask for confirmation: `Do you want to perform these actions? (yes/no)`
3. Type: `yes`
4. Create infrastructure (5-10 minutes)

### Check What Was Created

```bash
terraform output
```

**Shows:**
- VPC ID
- Subnet IDs
- ALB ARN
- ALB DNS name
- Other resource IDs

### Destroy (Delete) Infrastructure

```bash
# Delete development
terraform destroy -var-file="dev.tfvars"

# Delete staging
terraform destroy -var-file="staging.tfvars"
```

**Warning:** This DELETES all resources. Use carefully!

---

## 📊 What Gets Created

### Every Deployment Includes:

✅ **VPC** (Virtual Private Cloud)
- Your isolated network
- Configurable network range

✅ **Subnets** (Public + Private)
- Public: accessible from internet
- Private: internal only

✅ **Internet Gateway**
- Allows traffic from/to internet

✅ **NAT Gateway**
- Lets private subnets reach internet

✅ **Application Load Balancer (ALB)**
- Distributes traffic
- HTTP to HTTPS redirect

✅ **Security Groups**
- Firewall rules
- Port 80 (HTTP) and 443 (HTTPS) open

✅ **Route Tables**
- Network routing rules

✅ **Resource Naming** (Automatic)
- Format: `{project}-{environment}-{region_code}-{service}`
- Example: `acme-prod-use1-vpc`

✅ **Resource Tags** (Automatic)
- Project: acme
- Environment: prod
- Region: us-east-1
- Owner: Infrastructure
- ManagedBy: Terraform

---

## 🔍 Understanding Output

After `terraform apply`, you'll see:

```
Outputs:

vpc_id = "vpc-0123456789abcdef0"
vpc_cidr = "10.0.0.0/16"
public_subnet_ids = [
  "subnet-0123456789abcdef0",
  "subnet-0123456789abcdef1"
]
alb_dns_name = "acme-dev-aps1-alb-1234567890.ap-south-1.elb.amazonaws.com"
deployment_info = {
  environment = "dev"
  project = "acme"
  region = "ap-south-1"
}
```

**What this means:**

| Output | Purpose |
|--------|---------|
| `vpc_id` | Your VPC's ID (use for other resources) |
| `vpc_cidr` | Your network range |
| `public_subnet_ids` | Subnets accessible from internet |
| `alb_dns_name` | URL to access your load balancer |
| `deployment_info` | Summary of what was created |

---

## ⏱️ How Long?

| Action | Time |
|--------|------|
| terraform init | 2-3 minutes (first time) |
| terraform plan | 2-3 minutes |
| terraform apply | 8-12 minutes |
| terraform destroy | 5-10 minutes |

**Total first-time deployment:** ~15 minutes

---

## ✅ Pre-Deployment Checklist

Before you run `terraform apply`:

- [ ] AWS credentials configured (`aws configure`)
- [ ] In correct AWS account (run `aws sts get-caller-identity`)
- [ ] Terraform installed (`terraform --version` ≥ 1.7.0)
- [ ] In `terraform-aws-infra/project/` folder
- [ ] Selected correct `.tfvars` file
- [ ] Have team approval for production deployments
- [ ] S3 bucket and DynamoDB table exist (for state)

---

## 🐛 Troubleshooting Guide

### ❌ Problem: "No valid credential sources found"

```
Error: No valid credential sources found
```

**Why:** AWS credentials not configured on your machine

**Solution:**
```bash
aws configure
# Enter your:
# • AWS Access Key ID: [your-key]
# • AWS Secret Access Key: [your-secret]
# • Default region: ap-south-1
# • Default output format: json
```

**Verify it worked:**
```bash
aws sts get-caller-identity
# Shows your AWS account ID
```

---

### ❌ Problem: "S3 bucket does not exist"

```
Error: Error creating S3 bucket "acme-tfstate-dev-aps1": NoSuchBucket
```

**Why:** Terraform state bucket not created yet

**Solution:** Create S3 bucket first:
```bash
aws s3api create-bucket \
  --bucket acme-tfstate-dev-aps1 \
  --region ap-south-1 \
  --create-bucket-configuration LocationConstraint=ap-south-1
```

Then create DynamoDB lock table:
```bash
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=1,WriteCapacityUnits=1
```

---

### ❌ Problem: "State locked by other process"

```
Error: Error acquiring the state lock
```

**Why:** Another terraform command is running (or crashed)

**Fix in 30 seconds:** Wait for it to finish, or:
```bash
# Force unlock (use carefully!)
terraform force-unlock <LOCK_ID>
```

---

### ❌ Problem: "CIDR overlaps with existing VPC"

```
Error: CIDR block 10.0.0.0/16 conflicts with existing VPC
```

**Why:** You already have a VPC with this CIDR in same AWS account

**Solution:** Use different `.tfvars` file with unique CIDR:
```bash
# Instead of prod.tfvars (10.2.0.0/16)
# Use a different range like 10.30.0.0/16
```

---

### ❌ Problem: "Permission denied" errors

```
Error: Error creating VPC: UnauthorizedOperation
```

**Why:** Your AWS IAM user doesn't have necessary permissions

**Solution:** Ask AWS admin to grant these permissions:
```json
{
  "Effect": "Allow",
  "Action": [
    "ec2:CreateVpc",
    "ec2:CreateSubnet",
    "elasticloadbalancing:CreateLoadBalancer",
    "iam:CreateRole",
    "s3:*",
    "dynamodb:*"
  ],
  "Resource": "*"
}
```

---

## 📊 Troubleshooting Decision Tree

```
Something went wrong!
    │
    ├─ "No valid credential" ──► aws configure
    │
    ├─ "S3 bucket not found" ──► Create S3 bucket + DynamoDB table
    │
    ├─ "State locked" ──────► Wait 30 sec or force-unlock
    │
    ├─ "Permission denied" ──► Ask AWS admin for IAM permissions
    │
    ├─ "CIDR overlap" ──────► Use different tfvars with different CIDR
    │
    └─ Still not working ──► Contact infrastructure team
```

---

## 🎯 Real-World Deployment Examples

### Example 1: First-Time Development Setup

```bash
# Step 1: Navigate
cd terraform-aws-infra/project

# Step 2: Init (first time ONLY)
terraform init
# (Downloads providers, takes 2 min)

# Step 3: Plan
terraform plan -var-file="dev.tfvars"
# (Shows ~20 resources to create)

# Step 4: Review and apply
terraform apply -var-file="dev.tfvars"
# (Type 'yes' when prompted)
# (Waits 10 minutes)

# Step 5: See what was created
terraform output
# (Shows VPC ID, ALB DNS name, etc)

✅ Done! Development environment ready
```

---

### Example 2: Deploy Production Across 3 Regions

```bash
# Deploy Primary (Mumbai)
cd terraform-aws-infra/project
terraform apply -var-file="prod.tfvars"
✓ Complete (Mumbai)

# Deploy Secondary (USA)
terraform apply -var-file="prod-use1.tfvars"
✓ Complete (USA)

# Deploy Tertiary (Europe for GDPR)
terraform apply -var-file="prod-euw1.tfvars"
✓ Complete (Europe)

Result: High Availability + Disaster Recovery + Compliance
├── Mumbai: Primary (10.2.0.0/16)
├── USA: Failover (10.20.0.0/16)
└── Europe: GDPR (10.21.0.0/16)
```

---

### Example 3: Clean Up After Testing

```bash
# Delete development infrastructure
terraform destroy -var-file="dev.tfvars"

# Type: yes when prompted
# Wait 5-10 minutes
# All AWS resources deleted, S3 state stored

✓ Development cleaned up, ready for next test
```

---

### Example 4: Multi-Tenant Deployment

```bash
# Deploy TechCorp in production
terraform apply -var-file="client-techcorp-prod.tfvars"

Result:
├── Isolated VPC: 10.50.0.0/16
├── Isolated subnets
├── Isolated security groups
├── Auto-tagged: Project=techcorp, Client=techcorp
└── Separate state file per client

✓ Multi-tenant isolation achieved
```

---

## 📋 What's Hard-Coded (You Don't Need to Change)

These values are **already set** in `.tfvars` files:

```
Project name:              acme (or techcorp for multi-tenant)
Environment:              dev/stg/prod/dr
Region:                   ap-south-1/us-east-1/eu-west-1
VPC CIDR ranges:          10.0.0.0/16, 10.1.0.0/16, etc.
Subnet CIDR ranges:       10.0.1.0/24, 10.0.10.0/24, etc.
ALB enabled:              YES (creates load balancer)
NAT Gateway enabled:      YES (private subnets reach internet)
Deletion protection:      YES for prod (prevents accidental delete)
Flow logs:                NO for dev, YES for prod
Auto-tagging:             YES (all resources tagged automatically)
```

**No need to modify.** Just run the command.

---

## 🚨 Important Notes

### Production Deployments

```bash
# Always plan first
terraform plan -var-file="prod.tfvars"

# Review the plan output carefully

# Then apply when ready
terraform apply -var-file="prod.tfvars"
```

### Deletion Protection

Production environments have `deletion_protection = true`.

To delete production:
1. Edit `.tfvars` file
2. Change `enable_deletion_protection = false`
3. `terraform apply`
4. Then `terraform destroy`

### Multi-Region

All regions use **SAME infrastructure code**, just different parameters:

```bash
terraform apply -var-file="prod.tfvars"        # SAME main.tf
terraform apply -var-file="prod-use1.tfvars"   # SAME main.tf
```

No code changes needed. Everything consistent.

---

## 📚 Quick Reference

| Task | Command |
|------|---------|
| **Check AWS account** | `aws sts get-caller-identity` |
| **Initialize** | `terraform init` |
| **Plan for dev** | `terraform plan -var-file="dev.tfvars"` |
| **Deploy to dev** | `terraform apply -var-file="dev.tfvars"` |
| **Deploy to prod** | `terraform apply -var-file="prod.tfvars"` |
| **See outputs** | `terraform output` |
| **Delete env** | `terraform destroy -var-file="dev.tfvars"` |
| **Refresh state** | `terraform refresh -var-file="dev.tfvars"` |

---

## ✅ Your First Deployment

### Step-by-Step

```bash
# 1. Navigate to project
cd terraform-aws-infra/project

# 2. Check AWS access
aws sts get-caller-identity

# 3. Initialize (first time only)
terraform init

# 4. Plan
terraform plan -var-file="dev.tfvars"

# 5. Review the plan output

# 6. Apply
terraform apply -var-file="dev.tfvars"

# 7. When asked "Do you want to perform these actions?"
#    Type: yes

# 8. Wait 10 minutes

# 9. See what was created
terraform output
```

**Congratulations!** Infrastructure deployed! 🎉

---

## 🆘 Need Help?

### Infrastructure Team
- Check team documentation
- Review `.tfvars` file contents
- Ask AWS account owner

### Terraform Issues
- Run: `terraform validate` (checks syntax)
- Run: `terraform plan` (see what will change)
- Check `.tfvars` file for errors

### AWS Issues
- Check IAM permissions
- Verify AWS credentials: `aws configure`
- Check AWS account quotas

---

## 🎓 Key Takeaways

✅ **One command deploys everything:** `terraform apply -var-file="env.tfvars"`

✅ **All parameters pre-configured:** Just pick a `.tfvars` file

✅ **No code changes needed:** We handle naming, tagging, configuration

✅ **Consistent across regions:** Same infrastructure everywhere

✅ **Easy cleanup:** `terraform destroy -var-file="env.tfvars"`

✅ **Safe for production:** Deletion protection enabled by default

---

**You're ready to deploy infrastructure!** 🚀

Pick your environment → Run one command → Done! ✅
