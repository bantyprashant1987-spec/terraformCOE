#!/bin/bash

##############################################
# Terraform Deployment Script
# Single infrastructure code with runtime parameters
##############################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

print_header() {
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}$1${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
}

print_info() {
    echo -e "${CYAN}→ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Default values
ENVIRONMENT="dev"
REGION="ap-south-1"
REGION_CODE=""
VPC_CIDR="10.0.0.0/16"
PROJECT="acme"
ACTION="plan"
BACKEND_BUCKET=""

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -e|--environment)
            ENVIRONMENT="$2"
            shift 2
            ;;
        -r|--region)
            REGION="$2"
            shift 2
            ;;
        -c|--region-code)
            REGION_CODE="$2"
            shift 2
            ;;
        --vpc-cidr)
            VPC_CIDR="$2"
            shift 2
            ;;
        -p|--project)
            PROJECT="$2"
            shift 2
            ;;
        -a|--action)
            ACTION="$2"
            shift 2
            ;;
        -b|--backend-bucket)
            BACKEND_BUCKET="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: ./deploy.sh [options]"
            echo ""
            echo "Options:"
            echo "  -e, --environment ENV         Environment: dev, stg, prod, dr (default: dev)"
            echo "  -r, --region REGION           AWS region (default: ap-south-1)"
            echo "  -c, --region-code CODE        Region code: aps1, use1, euw1, etc. (auto-generated)"
            echo "  --vpc-cidr CIDR               VPC CIDR block (default: 10.0.0.0/16)"
            echo "  -p, --project NAME            Project name (default: acme)"
            echo "  -a, --action ACTION           Action: init, validate, plan, apply, destroy (default: plan)"
            echo "  -b, --backend-bucket BUCKET   S3 backend bucket name"
            echo ""
            echo "Examples:"
            echo "  ./deploy.sh                                           # Plan with defaults"
            echo "  ./deploy.sh -e prod -r us-east-1 -a apply           # Deploy prod in us-east-1"
            echo "  ./deploy.sh --vpc-cidr 10.1.0.0/16 -a apply         # Deploy with custom CIDR"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Normalize environment
case $ENVIRONMENT in
    stg|staging) ENV_NORMALIZED="stg" ;;
    prod|production) ENV_NORMALIZED="prod" ;;
    *) ENV_NORMALIZED="$ENVIRONMENT" ;;
esac

# Auto-generate region code if not provided
if [ -z "$REGION_CODE" ]; then
    case $REGION in
        ap-south-1) REGION_CODE="aps1" ;;
        us-east-1) REGION_CODE="use1" ;;
        us-west-2) REGION_CODE="usw2" ;;
        eu-west-1) REGION_CODE="euw1" ;;
        eu-central-1) REGION_CODE="euc1" ;;
        ap-southeast-1) REGION_CODE="apse1" ;;
        ap-northeast-1) REGION_CODE="apne1" ;;
        *) REGION_CODE=$(echo $REGION | cut -c1-4) ;;
    esac
fi

# Generate backend bucket name if not provided
if [ -z "$BACKEND_BUCKET" ]; then
    BACKEND_BUCKET="$PROJECT-tfstate-$ENV_NORMALIZED-$REGION_CODE"
fi

print_header "Terraform Deployment - Single Infrastructure Code"
echo ""
echo "📋 Configuration:"
echo "   Project:       $PROJECT"
echo "   Environment:   $ENV_NORMALIZED"
echo "   Region:        $REGION ($REGION_CODE)"
echo "   VPC CIDR:      $VPC_CIDR"
echo "   Backend:       $BACKEND_BUCKET"
echo "   Action:        $ACTION"
echo ""

# Terraform variables
TF_VARS="-var=project_name=$PROJECT -var=environment=$ENV_NORMALIZED -var=aws_region=$REGION -var=region_short_code=$REGION_CODE -var=vpc_cidr_block=$VPC_CIDR"

case $ACTION in
    init)
        print_info "Initializing Terraform..."
        terraform init \
            -backend-config="bucket=$BACKEND_BUCKET" \
            -backend-config="key=terraform.tfstate" \
            -backend-config="region=$REGION" \
            -backend-config="dynamodb_table=terraform-lock" \
            -backend-config="encrypt=true"
        ;;
    
    validate)
        print_info "Validating configuration..."
        terraform validate
        ;;
    
    plan)
        print_info "Creating deployment plan..."
        PLANFILE="$PROJECT-$ENV_NORMALIZED-$REGION_CODE-$(date +%Y%m%d-%H%M%S).tfplan"
        terraform plan -out=$PLANFILE $TF_VARS
        echo ""
        print_success "Plan saved to: $PLANFILE"
        ;;
    
    apply)
        print_info "Planning changes..."
        terraform plan -out=apply.tfplan $TF_VARS
        
        echo ""
        echo -e "${YELLOW}⚠️  This will create/modify AWS resources in $REGION ($ENV_NORMALIZED)${NC}"
        read -p "Continue? (yes/no) " -r RESPONSE
        
        if [ "$RESPONSE" = "yes" ]; then
            print_info "Applying changes..."
            terraform apply apply.tfplan
            echo ""
            print_success "Infrastructure deployed successfully!"
        else
            print_error "Apply cancelled."
        fi
        ;;
    
    destroy)
        print_info "Planning destruction..."
        terraform plan -destroy -out=destroy.tfplan $TF_VARS
        
        echo ""
        echo -e "${RED}⚠️  This will DELETE all infrastructure in $REGION ($ENV_NORMALIZED)!${NC}"
        read -p "Type 'destroy' to confirm: " -r RESPONSE
        
        if [ "$RESPONSE" = "destroy" ]; then
            print_info "Destroying infrastructure..."
            terraform apply destroy.tfplan
            echo ""
            print_success "Infrastructure destroyed."
        else
            print_error "Destroy cancelled."
        fi
        ;;
    
    refresh)
        print_info "Refreshing state..."
        terraform refresh $TF_VARS
        ;;
    
    output)
        print_info "Terraform Outputs:"
        echo ""
        terraform output
        ;;
    
    *)
        print_error "Unknown action: $ACTION"
        exit 1
        ;;
esac

echo ""
echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
