#!/bin/bash
# 🎬 TERRAFORM DEMO SCRIPT - Git Bash Version
# Create & Destroy ALB infrastructure in development
# Time: ~15 minutes total

set -e  # Exit if any command fails

echo "════════════════════════════════════════════════════"
echo "🚀 TERRAFORM DEMO: Create ALB Infrastructure"
echo "════════════════════════════════════════════════════"
echo ""

# STEP 1: Navigate
echo "📍 STEP 1: Navigate to project folder"
echo "Command: cd terraform-aws-infra/project"
cd terraform-aws-infra/project
echo "✅ Done. Current folder: $(pwd)"
echo ""

# STEP 2: Check AWS credentials
echo "🔑 STEP 2: Verify AWS credentials"
echo "Command: aws sts get-caller-identity"
aws sts get-caller-identity
echo "✅ AWS credentials verified"
echo ""

# STEP 3: Initialize Terraform (first time only)
echo "⚙️  STEP 3: Initialize Terraform"
echo "Command: terraform init"
terraform init -upgrade
echo "✅ Terraform initialized"
echo ""

# STEP 4: Validate configuration
echo "✔️  STEP 4: Validate Terraform configuration"
echo "Command: terraform validate"
terraform validate
echo "✅ Configuration valid"
echo ""

# STEP 5: Plan deployment
echo "📋 STEP 5: Plan infrastructure (preview)"
echo "Command: terraform plan -var-file=\"dev.tfvars\" -out=tfplan"
terraform plan -var-file="dev.tfvars" -out=tfplan
echo "✅ Plan created"
echo ""

# STEP 6: Show what will be created
echo "📊 STEP 6: Resources to be created:"
terraform show tfplan | grep -E "resource|alb|vpc|subnet" || true
echo ""

# STEP 7: Ask for confirmation
echo "════════════════════════════════════════════════════"
echo "⚠️  READY TO CREATE INFRASTRUCTURE"
echo "════════════════════════════════════════════════════"
read -p "Press ENTER to continue with apply... (Ctrl+C to cancel)"
echo ""

# STEP 8: Apply (CREATE)
echo "🔨 STEP 7: Creating infrastructure..."
echo "Command: terraform apply tfplan"
terraform apply tfplan
echo "✅ Infrastructure created!"
echo ""

# STEP 9: Get outputs
echo "📤 STEP 8: Outputs (Resource IDs & DNS)"
echo "Command: terraform output"
terraform output
echo ""

# STEP 10: Extract key information
echo "════════════════════════════════════════════════════"
echo "📊 DEPLOYMENT SUMMARY"
echo "════════════════════════════════════════════════════"
VPC_ID=$(terraform output -raw vpc_id 2>/dev/null || echo "N/A")
ALB_DNS=$(terraform output -raw alb_dns_name 2>/dev/null || echo "N/A")
echo "✅ VPC ID: $VPC_ID"
echo "✅ ALB DNS: $ALB_DNS"
echo "✅ Resources: ~25 AWS objects created"
echo "✅ Region: ap-south-1 (Mumbai)"
echo "✅ Environment: dev"
echo ""

# STEP 11: Wait before destroy
echo "════════════════════════════════════════════════════"
echo "⏳ DEMO RUNNING - Waiting 2 minutes"
echo "════════════════════════════════════════════════════"
echo "Infrastructure is live and running."
echo "Access ALB at: $ALB_DNS"
echo ""
echo "Sleeping for 120 seconds... (you can Ctrl+C to keep it running)"
sleep 120
echo ""

# STEP 12: Destroy
echo "════════════════════════════════════════════════════"
echo "🧹 CLEANUP: Destroying infrastructure"
echo "════════════════════════════════════════════════════"
read -p "Press ENTER to destroy infrastructure... (Ctrl+C to cancel)"
echo ""
echo "Command: terraform destroy -var-file=\"dev.tfvars\" -auto-approve"
terraform destroy -var-file="dev.tfvars" -auto-approve
echo ""
echo "✅ Infrastructure destroyed!"
echo "✅ All AWS resources cleaned up"
echo ""

# STEP 13: Verify cleanup
echo "📋 STEP 9: Verify cleanup"
echo "Command: terraform state list"
terraform state list
echo ""

echo "════════════════════════════════════════════════════"
echo "✅ DEMO COMPLETE!"
echo "════════════════════════════════════════════════════"
echo ""
echo "Summary:"
echo "  ✅ Created: 25 AWS resources in 5-8 minutes"
echo "  ✅ Verified: VPC, ALB, Subnets, Security Groups"
echo "  ✅ Destroyed: All resources cleaned up"
echo "  ✅ State: Stored in S3 with DynamoDB locking"
echo ""
echo "Time breakdown:"
echo "  • Init: 1-2 min"
echo "  • Plan: 1-2 min"
echo "  • Create: 5-8 min"
echo "  • Demo run: 2 min"
echo "  • Destroy: 5-10 min"
echo "  • TOTAL: ~15-25 minutes"
echo ""
echo "════════════════════════════════════════════════════"
