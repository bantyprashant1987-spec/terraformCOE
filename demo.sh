#!/bin/bash
# 🎯 QUICK DEMO COMMANDS - Git Bash
# Copy & paste these commands one by one in Git Bash

echo "🚀 Starting Terraform Demo..."

# Step 1: Navigate
cd terraform-aws-infra/project
echo "✅ Navigated to: $(pwd)"

# Step 2: Check AWS
aws sts get-caller-identity
echo "✅ AWS credentials verified"

# Step 3: Initialize (first time only)
terraform init
echo "✅ Terraform initialized"

# Step 4: Plan
terraform plan -var-file="dev.tfvars"
echo "✅ Plan complete - see resources above"

# Step 5: CREATE (takes 5-8 minutes)
echo ""
echo "🔨 CREATING INFRASTRUCTURE..."
terraform apply -var-file="dev.tfvars" -auto-approve
echo "✅ Infrastructure created!"

# Step 6: Show what was created
terraform output
echo "✅ Resources created and listed above"

# Step 7: Copy ALB DNS (demo your infrastructure)
ALB_DNS=$(terraform output -raw alb_dns_name 2>/dev/null)
echo ""
echo "📊 YOUR ALB IS LIVE AT:"
echo "   http://$ALB_DNS"
echo ""

# Step 8: Wait a bit
echo "⏳ Running for 2 minutes... (Ctrl+C to keep running longer)"
sleep 120

# Step 9: DESTROY (cleanup)
echo ""
echo "🧹 DESTROYING INFRASTRUCTURE..."
terraform destroy -var-file="dev.tfvars" -auto-approve
echo "✅ All resources destroyed!"

echo ""
echo "✅ DEMO COMPLETE!"
