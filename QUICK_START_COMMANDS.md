# 🚀 Quick Start - Create & Destroy Commands

> **Goal:** Deploy infrastructure in 5 minutes, then clean it up.

---

## 📋 Step-by-Step Commands

### ✅ STEP 1: Navigate to Project Directory

```bash
cd terraform-aws-infra/project
```

**What it does:** Takes you to the folder where infrastructure code lives

---

### ✅ STEP 2: Check AWS Access

```bash
aws sts get-caller-identity
```

**Expected output:**
```
{
    "UserId": "AIDAI...",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/your-name"
}
```

**If you see an error:**
```bash
aws configure
# Then enter your AWS credentials
```

---

### ✅ STEP 3: Initialize Terraform (First Time ONLY)

```bash
terraform init
```

**What it does:**
- Downloads Terraform providers (AWS)
- Sets up backend (S3 for state storage)
- Takes 2-3 minutes

**Expected output:**
```
Terraform has been successfully configured!
```

**Note:** Skip this step next time - only needed once!

---

### ✅ STEP 4: Review the Plan (See What Will Be Created)

```bash
terraform plan -var-file="dev.tfvars"
```

**What it does:**
- Shows all resources that WILL be created
- Shows ~20-25 AWS resources
- **Does NOT create anything yet**

**Expected output:**
```
Plan: 25 to add, 0 to change, 0 to destroy.
```

**Read the output carefully:**
- VPC: acme-dev-aps1-vpc
- Subnets: acme-dev-aps1-pub-1a, acme-dev-aps1-pri-1a
- Load Balancer: acme-dev-aps1-alb
- Security Groups, NAT Gateway, Routes, etc.

---

### ✅ STEP 5: CREATE Infrastructure (Apply)

```bash
terraform apply -var-file="dev.tfvars"
```

**What happens:**
1. Shows the plan again
2. Asks: `Do you want to perform these actions? (yes/no)`
3. Type: `yes`
4. **Resources are created** ⏳
5. Takes 8-12 minutes

**While it's running:**
- Watch as each resource is created
- VPC created... ✓
- Subnets created... ✓
- ALB created... ✓

**When done:**
```
Apply complete! Resources: 25 added, 0 changed, 0 destroyed.
```

---

### ✅ STEP 6: View What Was Created (Outputs)

```bash
terraform output
```

**Expected output:**
```
vpc_id = "vpc-0a1b2c3d4e5f6g7h8"
vpc_cidr_block = "10.0.0.0/16"

public_subnet_ids = [
  "subnet-0123456789abcdef0",
  "subnet-0123456789abcdef1"
]

private_subnet_ids = [
  "subnet-0123456789abcdef2",
  "subnet-0123456789abcdef3"
]

alb_dns_name = "acme-dev-aps1-alb-1234567890.ap-south-1.elb.amazonaws.com"

deployment_info = {
  "deployment_id" = "acme-dev-aps1"
  "environment"   = "dev"
  "region"        = "ap-south-1"
}
```

**Use these outputs:**
- VPC ID for other resources
- ALB DNS name to access load balancer
- Subnet IDs for launching instances

---

### ✅ STEP 7: DESTROY Infrastructure (Clean Up)

```bash
terraform destroy -var-file="dev.tfvars"
```

**What happens:**
1. Shows all resources that WILL be deleted
2. Asks: `Do you want to perform these actions? (yes/no)`
3. Type: `yes`
4. **Resources are deleted** ⏳
5. Takes 5-10 minutes

**While it's running:**
- Each resource is deleted
- Security Groups deleted... ✓
- Subnets deleted... ✓
- VPC deleted... ✓

**When done:**
```
Destroy complete! Resources: 25 destroyed.
```

**Result:** All AWS resources are gone! ✓

---

## 📊 Complete Timeline

| Step | Command | Time | Result |
|------|---------|------|--------|
| 1 | Navigate | 5 sec | In project folder |
| 2 | Check AWS | 5 sec | AWS access verified |
| 3 | Init | 2 min | Terraform ready (1st time only) |
| 4 | Plan | 2 min | See what will be created |
| 5 | Apply | 10 min | **Infrastructure created** ✅ |
| 6 | Output | 5 sec | See resource details |
| 7 | Destroy | 10 min | **Infrastructure deleted** ✅ |
| **TOTAL** | | **25 min** | Create + Destroy complete |

---

## 🎯 Copy-Paste All Commands at Once

If you want to run them quickly, copy all commands together:

```bash
# 1. Navigate
cd terraform-aws-infra/project

# 2. Check AWS
aws sts get-caller-identity

# 3. Initialize (first time only)
terraform init

# 4. Plan
terraform plan -var-file="dev.tfvars"

# 5. Create infrastructure
terraform apply -var-file="dev.tfvars"
# (Type: yes when prompted)

# 6. View outputs
terraform output

# (Wait 10 minutes for infrastructure to be ready)

# 7. Destroy infrastructure
terraform destroy -var-file="dev.tfvars"
# (Type: yes when prompted)

# Done! Infrastructure created and destroyed ✓
```

---

## 🔄 Different Environments

### Development Environment

```bash
# Create
terraform apply -var-file="dev.tfvars"

# Destroy
terraform destroy -var-file="dev.tfvars"
```

### Staging Environment

```bash
# Create
terraform apply -var-file="staging.tfvars"

# Destroy
terraform destroy -var-file="staging.tfvars"
```

### Production Environment

```bash
# Create
terraform apply -var-file="prod.tfvars"

# Destroy (with extra safety)
terraform destroy -var-file="prod.tfvars"
```

### Production USA (High Availability)

```bash
# Create
terraform apply -var-file="prod-use1.tfvars"

# Destroy
terraform destroy -var-file="prod-use1.tfvars"
```

### Production Europe (GDPR)

```bash
# Create
terraform apply -var-file="prod-euw1.tfvars"

# Destroy
terraform destroy -var-file="prod-euw1.tfvars"
```

---

## ⚙️ What These Commands Mean

| Command | What It Does |
|---------|-------------|
| `cd terraform-aws-infra/project` | Go to infrastructure folder |
| `aws sts get-caller-identity` | Verify AWS credentials work |
| `terraform init` | Download providers + setup |
| `terraform plan` | Preview what will be created (safe - no changes) |
| `terraform apply` | **Actually create resources** |
| `terraform output` | Show created resource IDs |
| `terraform destroy` | **Delete all resources** |

---

## ⚠️ Important Notes

### Before Creating

✅ Verify AWS account:
```bash
aws sts get-caller-identity
# Should show your account ID and user name
```

✅ Verify Terraform version:
```bash
terraform --version
# Should be >= 1.7.0
```

✅ Verify you're in the right folder:
```bash
pwd
# Should show: .../terraform-aws-infra/project
```

---

### During Apply

⏳ **Wait 10+ minutes** - Resource creation takes time

✓ Watch for progress:
```
aws_vpc.this: Creating...
aws_vpc.this: Creation complete after 2s
aws_subnet.public[0]: Creating...
aws_subnet.public[0]: Creation complete after 1s
```

🔴 **If it fails:**
- Check error message
- See troubleshooting section below

---

### During Destroy

⏳ **Wait 5-10 minutes** - Resource deletion takes time

✓ Watch for progress:
```
aws_lb.this[0]: Destroying...
aws_lb.this[0]: Destruction complete after 3s
aws_security_group.alb: Destroying...
aws_security_group.alb: Destruction complete after 2s
```

🔴 **If it fails:**
- Deletion protection may be enabled (for prod)
- Edit .tfvars file and disable deletion_protection

---

## 🐛 Troubleshooting

### Problem: "No valid credential sources found"

```bash
aws configure
# Enter:
# AWS Access Key ID: [your-key]
# AWS Secret Access Key: [your-secret]
# Default region: ap-south-1
# Default output format: json
```

---

### Problem: "Terraform not found"

```bash
# Install Terraform
# Download from: https://www.terraform.io/downloads

# Verify installation
terraform --version
# Should show: Terraform v1.7.x
```

---

### Problem: "S3 bucket does not exist"

```bash
# Create S3 bucket for state
aws s3api create-bucket \
  --bucket acme-tfstate-dev-aps1 \
  --region ap-south-1 \
  --create-bucket-configuration LocationConstraint=ap-south-1

# Create DynamoDB table for locks
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=1,WriteCapacityUnits=1
```

---

### Problem: "Permission denied" or "UnauthorizedOperation"

Your IAM user needs these permissions:
```json
{
  "Effect": "Allow",
  "Action": [
    "ec2:*",
    "elasticloadbalancing:*",
    "iam:*",
    "s3:*",
    "dynamodb:*"
  ],
  "Resource": "*"
}
```

Ask your AWS admin to grant these permissions.

---

### Problem: Cannot destroy production

Production has deletion protection enabled:

```bash
# Edit prod.tfvars
# Change: enable_deletion_protection = false

# Then apply to disable protection
terraform apply -var-file="prod.tfvars"

# Then destroy
terraform destroy -var-file="prod.tfvars"
```

---

## 🎬 Real Demo Scenario

### Scenario: Create Dev, Test, Destroy

```bash
# Navigate
cd terraform-aws-infra/project

# Verify access
aws sts get-caller-identity

# Initialize (first time)
terraform init

# Preview
terraform plan -var-file="dev.tfvars"
# (Read output, verify 25 resources)

# Create
terraform apply -var-file="dev.tfvars"
# (Type: yes)
# (Wait 10 minutes)

# See what was created
terraform output
# (Note the VPC ID and ALB DNS name)

# Test infrastructure
# (Launch an instance, test load balancer, etc)

# Clean up
terraform destroy -var-file="dev.tfvars"
# (Type: yes)
# (Wait 5 minutes)

# Verify cleanup
# (All resources should be deleted from AWS)

echo "✅ Demo complete!"
```

---

## 🎯 Next Steps After Destroy

### Deploy to Staging

```bash
terraform apply -var-file="staging.tfvars"
```

### Deploy to Production

```bash
terraform apply -var-file="prod.tfvars"
```

### Deploy to Multiple Regions

```bash
terraform apply -var-file="prod.tfvars"        # Asia
terraform apply -var-file="prod-use1.tfvars"   # USA
terraform apply -var-file="prod-euw1.tfvars"   # Europe
```

---

## 📚 Command Reference

### Quick Commands

```bash
# Initialize
terraform init

# Validate syntax
terraform validate

# Format code
terraform fmt

# Plan
terraform plan -var-file="dev.tfvars"

# Apply (create)
terraform apply -var-file="dev.tfvars"

# Outputs
terraform output

# State (show resources)
terraform state list

# Destroy (delete)
terraform destroy -var-file="dev.tfvars"

# Refresh state
terraform refresh -var-file="dev.tfvars"
```

---

## ✅ Success Checklist

After `terraform apply`:

- [ ] VPC created (check AWS console)
- [ ] Subnets created (2 public, 2 private)
- [ ] ALB created and running
- [ ] Security groups created
- [ ] NAT Gateway created
- [ ] State file in S3
- [ ] All resources tagged correctly

After `terraform destroy`:

- [ ] VPC deleted
- [ ] Subnets deleted
- [ ] ALB deleted
- [ ] Security groups deleted
- [ ] NAT Gateway deleted
- [ ] AWS console shows no resources
- [ ] State file still in S3 (for audit trail)

---

## 🎓 Key Takeaways

✅ **Create:** `terraform apply -var-file="env.tfvars"`

✅ **Destroy:** `terraform destroy -var-file="env.tfvars"`

✅ **Always plan first:** `terraform plan -var-file="env.tfvars"`

✅ **Check outputs:** `terraform output`

✅ **One command per environment** - No manual steps needed

---

## 🚀 You're Ready!

```bash
cd terraform-aws-infra/project
terraform apply -var-file="dev.tfvars"
```

Deploy infrastructure in one command! 🎉

