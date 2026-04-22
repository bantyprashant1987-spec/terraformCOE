# CI/CD Quick Reference

## Supported Parameters

All CI/CD templates accept these parameters:

```
--environment, -e    dev|stg|staging|prod|production|dr
--region, -r         AWS region (ap-south-1, us-east-1, etc)
--project, -p        Project/Company name (default: acme)
--action, -a         init|validate|plan|apply|destroy|output
--region-code, -c    Region code (auto if empty: aps1, use1)
--vpc-cidr           VPC CIDR block (default: 10.0.0.0/16)
--backend-bucket, -b Backend bucket (auto if empty)
```

---

## 🔵 GitHub Actions

### Trigger via UI
1. Go to **Actions** tab
2. Select **"Terraform Deploy"** workflow
3. Click **"Run workflow"**
4. Fill parameters:
   - Environment
   - Region
   - Project
   - Action
   - VPC CIDR (optional)
5. Click **"Run workflow"**

### Common Scenarios

```yaml
# Deploy to dev
Environment: dev
Region: ap-south-1
Action: apply

# Plan for prod
Environment: prod
Region: us-east-1
Action: plan

# Different company
Project: techcorp
Environment: prod
Action: apply

# Custom network
VPC CIDR: 10.1.0.0/16
Environment: dev
Action: apply
```

### Secrets Required
```
AWS_ROLE_TO_ASSUME: arn:aws:iam::123456789:role/terraform-role
```

---

## 🟠 GitLab CI

### Automatic (develop branch)
```bash
git push origin develop
# Validates automatically
# Plans dev automatically
```

### Manual Trigger

**For Staging:**
1. Go to **CI/CD → Pipelines**
2. Find your pipeline
3. Click play icon on **plan:staging**
4. Review plan
5. Click play icon on **apply:staging**
6. Approve if prompted
7. Done

**For Production:**
1. Go to **CI/CD → Pipelines**
2. Click play icon on **plan:production**
3. Review plan output
4. Click play icon on **apply:production**
5. Require 2 approvals (check project settings)
6. Both approvers approve
7. Done

### Environment Variables
```
AWS_ACCESS_KEY_ID: your-key
AWS_SECRET_ACCESS_KEY: your-secret
AWS_DEFAULT_REGION: ap-south-1
```

### Pipeline Structure
```
develop → validate (auto) → plan:dev (auto) → apply:dev (manual)
main    → validate (auto) → plan:stg (manual) → apply:stg (manual)
       → plan:prod (manual) → apply:prod (manual + approval)
```

---

## 🔷 Azure Pipelines

### Trigger Pipeline
1. Click **"Run pipeline"** button
2. Select branch
3. Click **"Variables"**
4. Fill in parameters
5. Click **"Run"**

### Parameters in UI
```
ENVIRONMENT:  prod
REGION:       us-east-1
PROJECT:      acme
ACTION:       apply
VPC_CIDR:     10.1.0.0/16
```

### Stages
```
Stage 1: Validate (automatic)
Stage 2: Plan (automatic)
Stage 3: Apply (requires approval for prod)
```

### Service Connection
```
Azure DevOps → Project Settings → Service Connections
Create: Azure Resource Manager
Auth: Workload Identity Federation (OIDC)
Trust: Your repository
```

---

## 🟣 Jenkins

### Trigger Build

1. Click **"Build with Parameters"**
2. Fill in parameters:
   - ENVIRONMENT: dev/stg/prod
   - REGION: ap-south-1
   - PROJECT: acme
   - ACTION: init/plan/apply
   - VPC_CIDR: (optional)
   - REGION_CODE: (optional, auto)
   - BACKEND_BUCKET: (optional, auto)
3. Click **"Build"**

### Pipeline Stages
```
1. Display Configuration
2. Checkout Code
3. Setup Terraform
4. Validate
5. Plan
6. [Approval for prod]
7. Apply
8. Output
```

### Credentials
```
Manage Jenkins → Manage Credentials → AWS Credentials
ID: aws-terraform
Access Key: your-key
Secret Key: your-secret
```

### Approval Groups
```
Create user group: terraform-admins
Add users to group
Job requires: terraform-admins approval
```

---

## 🟡 AWS CodePipeline + CodeBuild

### Trigger Pipeline
1. Push code to repository
   ```bash
   git commit -m "deploy"
   git push origin main
   ```
2. Pipeline automatically triggers
3. Review plan in CodeBuild logs
4. Click **"Review"** in pipeline
5. Click **"Approve"** for manual approval stage
6. Pipeline continues to apply

### Environment Variables (CodeBuild)
```
ENVIRONMENT=prod
REGION=us-east-1
PROJECT=acme
ACTION=apply
VPC_CIDR=10.1.0.0/16
```

### Pipeline Stages
```
1. Source (Git)
2. Build (CodeBuild - runs buildspec.yml)
3. Manual Approval (for prod)
4. Deploy (CodeBuild with apply action)
```

### Setup
```bash
# Create CodeBuild project
aws codebuild create-project \
  --name terraform-deploy \
  --source type=GITHUB,location=https://github.com/org/repo \
  --artifacts type=NO_ARTIFACTS \
  --environment type=LINUX_CONTAINER,image=aws/codebuild/standard:5.0

# Create CodePipeline
aws codepipeline create-pipeline --cli-input-json file://pipeline.json
```

---

## 📋 Complete Command Examples

### Example 1: GitHub Actions
```yaml
Environment: prod
Region: us-east-1
Project: acme
Action: apply

→ ./deploy.sh -e prod -r us-east-1 -p acme -a apply
```

### Example 2: GitLab CI
```yaml
ENVIRONMENT: prod
REGION: us-east-1
PROJECT: acme
ACTION: apply

→ ./deploy.sh -e prod -r us-east-1 -p acme -a apply
```

### Example 3: Azure Pipelines
```yaml
environment: prod
region: us-east-1
project: acme
action: apply

→ ./deploy.sh -e prod -r us-east-1 -p acme -a apply
```

### Example 4: Jenkins
```groovy
ENVIRONMENT=prod
REGION=us-east-1
PROJECT=acme
ACTION=apply

→ ./deploy.sh -e prod -r us-east-1 -p acme -a apply
```

### Example 5: CodeBuild
```yaml
ENVIRONMENT=prod
REGION=us-east-1
PROJECT=acme
ACTION=apply

→ ./deploy.sh -e prod -r us-east-1 -p acme -a apply
```

---

## 🔄 Common Workflows

### Workflow 1: Dev Deploy
```
All Platforms:
  environment=dev, action=apply
  
→ ./deploy.sh -e dev -a apply
→ Deploys to ap-south-1 (default)
→ Takes ~5 minutes
```

### Workflow 2: Prod with Approval
```
All Platforms:
  environment=prod, action=apply
  
→ Requires manual approval
→ ./deploy.sh -e prod -a apply
→ Takes ~10 minutes (plus approval wait)
```

### Workflow 3: Multi-Region
```
Run 3 separate deployments:

1. environment=prod, region=ap-south-1
   ./deploy.sh -e prod -r ap-south-1 -a apply

2. environment=prod, region=us-east-1
   ./deploy.sh -e prod -r us-east-1 -a apply

3. environment=prod, region=eu-west-1
   ./deploy.sh -e prod -r eu-west-1 -a apply
```

### Workflow 4: Multi-Client
```
Run per client:

1. project=client-1, environment=prod
   ./deploy.sh -p client-1 -e prod -a apply

2. project=client-2, environment=prod
   ./deploy.sh -p client-2 -e prod -a apply

3. project=client-3, environment=prod
   ./deploy.sh -p client-3 -e prod -a apply
```

---

## 🧪 Testing Locally First

Before running in CI/CD, test locally:

```bash
cd terraform-aws-infra/project

# Initialize
./deploy.sh -e dev -a init

# Validate
./deploy.sh -e dev -a validate

# Plan
./deploy.sh -e dev -a plan

# Review output, then apply
./deploy.sh -e dev -a apply

# Check results
./deploy.sh -e dev -a output
```

If local deployment works, CI/CD deployment will also work!

---

## ⚠️ Approval Gates

### For Production Changes
```
All platforms should require approval:
- Manual approval stage
- Required approvers (2+)
- Timeout (24 hours recommended)
```

### For Destroy Operations
```
Extra caution for destroy:
- Manual approval (required)
- Additional confirmation
- Log all destroy operations
```

### Setup per Platform

**GitHub Actions:**
Automatic for prod (built into template)

**GitLab CI:**
Create approval rule in project settings

**Azure Pipelines:**
Create environment with approval checks

**Jenkins:**
Create user group terraform-admins

**CodePipeline:**
Add manual approval action

---

## 🔐 Credentials

### GitHub
```bash
# Set secret
Settings → Secrets → Actions → New repository secret
Name: AWS_ROLE_TO_ASSUME
Value: arn:aws:iam::123456789:role/terraform-role
```

### GitLab
```bash
# Set variables
Settings → CI/CD → Variables
AWS_ACCESS_KEY_ID: key
AWS_SECRET_ACCESS_KEY: secret
```

### Azure
```bash
# Create service connection
Project Settings → Service Connections
Type: Azure Resource Manager
Auth: Workload Identity Federation
```

### Jenkins
```bash
# Add credentials
Manage Jenkins → Manage Credentials
Type: AWS Credentials
ID: aws-terraform
```

### CodeBuild
```bash
# Set environment variables
CodeBuild project settings
ENVIRONMENT: dev
REGION: ap-south-1
PROJECT: acme
ACTION: apply
```

---

## 🎯 Parameter Combinations

### All Working Combinations

```
Dev:
  env=dev, region=ap-south-1, project=acme, action=apply

Staging:
  env=stg, region=ap-south-1, project=acme, action=apply

Production US:
  env=prod, region=us-east-1, project=acme, action=apply

Production EU:
  env=prod, region=eu-west-1, project=acme, action=apply

Disaster Recovery:
  env=dr, region=us-east-1, project=acme, action=apply

Different Company:
  env=prod, region=ap-south-1, project=techcorp, action=apply

Custom Network:
  env=dev, region=ap-south-1, vpc_cidr=10.1.0.0/16, action=apply
```

---

## 📊 Execution Times

| Action | Time | Notes |
|--------|------|-------|
| validate | 2-3 min | Checks HCL syntax |
| plan | 5-7 min | Creates terraform plan |
| apply | 8-12 min | Creates infrastructure |
| destroy | 5-10 min | Removes infrastructure |
| output | <1 min | Gets deployment outputs |

---

## 🐛 Debugging

### GitHub Actions
```
Go to Actions → Click failed job → View logs
```

### GitLab CI
```
Go to CI/CD → Pipelines → Click job → See logs
```

### Azure Pipelines
```
Go to Pipelines → Click pipeline → View logs
```

### Jenkins
```
Go to job → Click build number → See console output
```

### CodeBuild
```
Go to CodeBuild → Select project → View build logs
```

---

## ✅ Pre-Deployment Checklist

- [ ] AWS credentials configured
- [ ] State backend bucket exists
- [ ] DynamoDB lock table exists
- [ ] Approval gates configured for prod
- [ ] Local test passed
- [ ] Team notified
- [ ] Rollback plan ready

---

## 🚀 Summary

All CI/CD platforms now:
✅ Accept same parameters  
✅ Call same deploy.sh  
✅ Run same terraform code  
✅ Support approval gates  
✅ Collect same outputs  

**One deployment script. Multiple platforms. Enterprise-ready.** 🎉

