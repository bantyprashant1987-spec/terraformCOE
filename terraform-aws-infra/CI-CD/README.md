# CI/CD Templates & Setup

This folder contains **production-ready CI/CD templates** for integrating the reusable Terraform infrastructure with popular platforms.

## 📁 Files

| File | Purpose | Platform |
|------|---------|----------|
| `.github/workflows/terraform-deploy.yml` | GitHub Actions workflow | GitHub |
| `.gitlab-ci.yml` | GitLab CI/CD pipeline | GitLab |
| `azure-pipelines.yml` | Azure Pipelines configuration | Azure DevOps |
| `Jenkinsfile` | Jenkins declarative pipeline | Jenkins |
| `buildspec.yml` | AWS CodeBuild specification | AWS CodePipeline/CodeBuild |
| `CI-CD_INTEGRATION_GUIDE.md` | Complete integration guide (read this first!) | All platforms |
| `QUICK_REFERENCE.md` | Quick setup & command reference | All platforms |

---

## 🚀 Quick Start

### Choose Your Platform

#### GitHub
```bash
1. Copy .github/workflows/terraform-deploy.yml to your repo
2. Create GitHub secret: AWS_ROLE_TO_ASSUME
3. Go to Actions tab → Select "Terraform Deploy" → Run workflow
4. Fill in parameters and deploy
```

#### GitLab
```bash
1. Copy .gitlab-ci.yml to repository root
2. Configure CI/CD variables: AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY
3. Push to develop branch (auto validates)
4. Manual trigger for staging/prod (all in GitLab UI)
```

#### Azure Pipelines
```bash
1. Copy azure-pipelines.yml to repository root
2. Create Azure DevOps Pipeline
3. Create Service Connection (OIDC recommended)
4. Click "Run Pipeline" and fill parameters
```

#### Jenkins
```bash
1. Copy Jenkinsfile to repository root
2. Create Pipeline job in Jenkins
3. Point to repository and Jenkinsfile
4. Click "Build with Parameters" and fill parameters
```

#### AWS CodePipeline + CodeBuild
```bash
1. Copy buildspec.yml to repository root
2. Create CodeBuild project
3. Create CodePipeline with GitHub/CodeCommit source
4. Push code or manually trigger pipeline
```

---

## 🎯 Key Concept

**All platforms use the SAME deployment mechanism:**

```
User selects parameters (environment, region, project, action)
          ↓
CI/CD platform calls: ./deploy.sh -e prod -r us-east-1 -a apply
          ↓
Terraform executes (same code as local)
          ↓
Infrastructure deployed
```

**No platform-specific Terraform code.**  
**No duplicated logic.**  
**One deployment script. Multiple platforms.**

---

## 📊 Platform Comparison

| Feature | GitHub | GitLab | Azure | Jenkins | CodeBuild |
|---------|--------|--------|-------|---------|-----------|
| **OIDC Auth** | ✅ | ✅ | ✅ | ⚠️ | ✅ |
| **Auto-validate** | ⚠️ | ✅ | ✅ | ⚠️ | ✅ |
| **Approval Gates** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Cost** | Free | Free | $0.002/min | Free | $0.005/min |
| **Ease of Setup** | Easy | Easy | Medium | Hard | Medium |
| **Best For** | GitHub repos | GitLab repos | Azure orgs | Enterprise | AWS-native |

---

## 🔐 Security

### All Templates Include:
✅ OIDC authentication (no long-lived keys)  
✅ Approval gates for production  
✅ Environment-based approval policies  
✅ AWS credential handling best practices  
✅ Secret management via platform-native tools  

### Setup Checklist:
- [ ] Create AWS IAM role for CI/CD
- [ ] Configure OIDC trust relationship
- [ ] Add approval gates for prod
- [ ] Enable CloudTrail logging
- [ ] Set up state backend with encryption
- [ ] Configure DynamoDB state locking

---

## 📖 Documentation

### 1. **Start Here:** [CI-CD_INTEGRATION_GUIDE.md](CI-CD_INTEGRATION_GUIDE.md)
Complete guide for all platforms. Read this first!

### 2. **Quick Reference:** [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
Common commands and setup steps for each platform.

### 3. **Template Files:**
- `.github/workflows/terraform-deploy.yml` - GitHub Actions
- `.gitlab-ci.yml` - GitLab CI
- `azure-pipelines.yml` - Azure Pipelines
- `Jenkinsfile` - Jenkins
- `buildspec.yml` - AWS CodeBuild

---

## 🔄 Common Workflows

### Develop → Test → Deploy

```
1. Developer: git commit → push to feature branch
2. CI/CD: Validate Terraform
3. Developer: Create pull request
4. CI/CD: Show plan in PR comments
5. Team: Reviews and approves
6. Merge: Merges to main
7. CI/CD: Auto-applies to prod (with approval)
```

### Manual Deployment

```
DevOps: Go to CI/CD platform
DevOps: Click "Run Pipeline" / "Build with Parameters"
DevOps: Select environment=prod, action=plan
DevOps: Reviews plan
DevOps: Click "Run Pipeline" again with action=apply
DevOps: Approves deployment
CI/CD: Deploys infrastructure
```

### Multi-Region Deployment

```bash
# Same pipeline, different parameters
./deploy.sh -e prod -r ap-south-1 -a apply
./deploy.sh -e prod -r us-east-1 -a apply
./deploy.sh -e prod -r eu-west-1 -a apply
```

---

## 🎓 Examples

### Example 1: Deploy to Dev (GitHub Actions)

```yaml
# User inputs via GitHub UI:
Environment: dev
Region: ap-south-1
Project: acme
Action: apply

# GitHub Actions runs:
./deploy.sh -e dev -r ap-south-1 -p acme -a apply

# Result: Dev infrastructure deployed
```

### Example 2: Deploy to Prod (GitLab CI)

```bash
# Push to main branch
git push origin main

# GitLab CI runs:
# 1. Validate (automatic)
# 2. Plan:prod (manual trigger)
# 3. Review plan
# 4. Apply:prod (manual with approval)

# Result: Prod infrastructure deployed after approval
```

### Example 3: Multi-Environment (Jenkins)

```groovy
// Jenkins shows parameters:
ENVIRONMENT = [dev, stg, prod, dr]
REGION = [ap-south-1, us-east-1, eu-west-1]
ACTION = [plan, apply, destroy]

// User selects: prod, us-east-1, apply
// Jenkins runs: ./deploy.sh -e prod -r us-east-1 -a apply
```

---

## 🛠️ Setup by Platform

### GitHub Actions
**Time: 5 minutes**
1. Copy workflow file
2. Create secret
3. Done!

### GitLab CI
**Time: 5 minutes**
1. Copy CI file
2. Set variables
3. Push code
4. Done!

### Azure Pipelines
**Time: 10 minutes**
1. Copy pipeline file
2. Create service connection
3. Create pipeline in UI
4. Done!

### Jenkins
**Time: 15 minutes**
1. Copy Jenkinsfile
2. Create Pipeline job
3. Configure credentials
4. Done!

### AWS CodePipeline
**Time: 20 minutes**
1. Copy buildspec
2. Create CodeBuild project
3. Create CodePipeline
4. Done!

---

## 🔗 Integration Steps

### Step 1: Choose Platform
Pick your CI/CD platform based on your infrastructure.

### Step 2: Copy Template
Copy the relevant template file to your repository.

### Step 3: Configure Credentials
Set up AWS credentials (OIDC recommended).

### Step 4: Test Locally First
```bash
cd terraform-aws-infra/project
./deploy.sh -e dev -a init
./deploy.sh -e dev -a plan
```

### Step 5: Trigger from CI/CD
Manually trigger or push code to trigger pipeline.

### Step 6: Review Outputs
Check pipeline logs and deployment outputs.

---

## ✅ What You Get

**Golden Templates for:**
- ✅ GitHub Actions (workflow_dispatch, OIDC, approvals)
- ✅ GitLab CI (manual triggers, environment-based, auto-validate)
- ✅ Azure Pipelines (matrix deployments, service connections)
- ✅ Jenkins (declarative pipeline, parameterized builds)
- ✅ AWS CodeBuild (buildspec, artifact management)

**Features in All Templates:**
- ✅ Parameter input UI
- ✅ AWS credential handling
- ✅ Terraform validation
- ✅ Plan display
- ✅ Approval gates for prod
- ✅ Destroy protection
- ✅ Output collection
- ✅ Error handling

---

## 🎯 Next Steps

1. **Read:** [CI-CD_INTEGRATION_GUIDE.md](CI-CD_INTEGRATION_GUIDE.md) (complete guide)
2. **Copy:** Template for your platform
3. **Configure:** Credentials and environment variables
4. **Test:** Local deployment first (./deploy.sh)
5. **Deploy:** Via CI/CD platform

---

## 📞 Troubleshooting

| Issue | Solution |
|-------|----------|
| **Terraform not found** | Template installs it; check permissions |
| **AWS creds invalid** | Verify secret/environment variable names |
| **Backend bucket error** | Create bucket or run init first |
| **Permission denied** | Check IAM role and policy |
| **State locked** | Another deployment in progress; wait or unlock |

---

## 🚀 You Now Have

✅ Production-ready CI/CD templates for 5 platforms  
✅ Enterprise-grade security (OIDC, approval gates)  
✅ Full documentation and examples  
✅ Parameter-driven deployments  
✅ Same deploy.sh works everywhere  
✅ Zero code duplication  

**Choose your platform. Deploy with confidence.** 🎉

