# Determine region short code if not provided
locals {
  region_code = var.region_short_code != "" ? var.region_short_code : lookup(
    var.region_code_map,
    var.aws_region,
    substr(var.aws_region, 0, 4)
  )
  
  # Standard naming convention: {project}-{environment}-{region_code}-{service}
  name_prefix = "${var.project_name}-${var.environment}-${local.region_code}"
  
  # Use provided CIDR or fallback to cidr_map
  vpc_cidr      = var.vpc_cidr_block
  public_cidrs  = var.public_subnet_cidrs
  private_cidrs = var.private_subnet_cidrs
}

# Get available AZs in the region
data "aws_availability_zones" "available" {
  state = "available"
}

# VPC Module
module "vpc" {
  source = "../../terraform-aws-modules/modules/networking/vpc"

  cidr_block             = local.vpc_cidr
  public_subnet_cidrs    = local.public_cidrs
  private_subnet_cidrs   = local.private_cidrs
  availability_zones     = slice(data.aws_availability_zones.available.names, 0, length(local.public_cidrs))
  enable_nat_gateway     = var.enable_nat_gateway
  
  name                   = "${local.name_prefix}-vpc"
  
  tags = merge(
    var.common_tags,
    {
      Name        = "${local.name_prefix}-vpc"
      Environment = var.environment
    }
  )
}

# Security Group for ALB
resource "aws_security_group" "alb" {
  count       = var.enable_alb ? 1 : 0
  name        = "${local.name_prefix}-alb-sg"
  description = "Security group for ALB"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${local.name_prefix}-alb-sg"
    }
  )
}

# ALB Module
module "alb" {
  count    = var.enable_alb ? 1 : 0
  source   = "../../terraform-aws-modules/modules/networking/alb"

  name               = "${local.name_prefix}-alb"
  internal           = var.alb_internal
  load_balancer_type = "application"
  
  subnets            = module.vpc.public_subnet_ids
  security_groups    = [aws_security_group.alb[0].id]

  enable_deletion_protection = var.environment == "prod" ? true : false
  enable_http2               = true
  enable_cross_zone_load_balancing = true

  tags = merge(
    var.common_tags,
    {
      Name = "${local.name_prefix}-alb"
    }
  )
}

# ALB HTTP Listener (redirect to HTTPS)
resource "aws_lb_listener" "http" {
  count             = var.enable_alb ? 1 : 0
  load_balancer_arn = module.alb[0].alb_arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${local.name_prefix}-alb-listener-http"
    }
  )
}

# ALB HTTPS Listener (requires valid certificate ARN to be fully functional)
resource "aws_lb_listener" "https" {
  count             = var.enable_alb ? 1 : 0
  load_balancer_arn = module.alb[0].alb_arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = var.acm_certificate_arn != "" ? var.acm_certificate_arn : null
  ssl_policy        = var.acm_certificate_arn != "" ? "ELBSecurityPolicy-TLS-1-2-2017-01" : null

  # Default action requires a target group (set to placeholder)
  # Users should create target groups and rules separately
  dynamic "default_action" {
    for_each = var.acm_certificate_arn != "" ? [1] : []
    content {
      type = "fixed-response"
      
      fixed_response {
        content_type = "text/plain"
        message_body = "OK"
        status_code  = "200"
      }
    }
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${local.name_prefix}-alb-listener-https"
    }
  )

  depends_on = [aws_lb_listener.http]
}
