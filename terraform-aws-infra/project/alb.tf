# ============================================================================
# ALB - Application Load Balancer Configuration
# ============================================================================
# Creates public-facing load balancer and listeners
#
# ARCHITECTURE:
#   Internet → ALB (public subnet) → Target Groups → Private Services
#
# USAGE:
#   - Edit dev.tfvars: enable_alb = true/false
#   - Edit dev.tfvars: alb_internal = false (for public access)
#   - Edit dev.tfvars: acm_certificate_arn = "arn:aws:acm:..." (for HTTPS)

# ============================================================================
# SECURITY GROUP: ALB
# ============================================================================
# Allows inbound traffic from internet on ports 80 and 443

resource "aws_security_group" "alb" {
  count       = var.enable_alb ? 1 : 0
  name        = "${local.name_prefix}-alb-sg"
  description = "Security group for ALB - allows HTTP/HTTPS from internet"
  vpc_id      = module.vpc.vpc_id

  # Allow HTTP from anywhere
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP from internet"
  }

  # Allow HTTPS from anywhere
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS from internet"
  }

  # Allow all outbound traffic to reach target groups
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All traffic outbound"
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${local.name_prefix}-alb-sg"
    }
  )
}

# ============================================================================
# ALB - Application Load Balancer
# ============================================================================
# Public-facing load balancer in public subnets

module "alb" {
  count    = var.enable_alb ? 1 : 0
  source   = "../../terraform-aws-modules/modules/networking/alb"

  # Basic configuration
  name               = "${local.name_prefix}-alb"
  internal           = var.alb_internal              # false = public, true = private
  load_balancer_type = "application"
  
  # Network placement
  subnets         = module.vpc.public_subnet_ids    # Public subnets only!
  security_groups = [aws_security_group.alb[0].id]

  # Protection
  enable_deletion_protection = var.environment == "prod" ? true : false
  enable_http2               = true
  enable_cross_zone_load_balancing = true

  # Tagging
  tags = merge(
    var.common_tags,
    {
      Name = "${local.name_prefix}-alb"
    }
  )
}

# ============================================================================
# ALB LISTENER: HTTP
# ============================================================================
# Routes HTTP (port 80) traffic to target groups
# If HTTPS certificate provided: redirects to HTTPS
# Otherwise: routes to default target group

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

# ============================================================================
# ALB LISTENER: HTTPS
# ============================================================================
# Routes HTTPS (port 443) traffic (requires ACM certificate)
# Only created if acm_certificate_arn is provided in dev.tfvars

resource "aws_lb_listener" "https" {
  count             = var.enable_alb && var.acm_certificate_arn != "" ? 1 : 0
  load_balancer_arn = module.alb[0].alb_arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = var.acm_certificate_arn
  ssl_policy        = "ELBSecurityPolicy-TLS-1-2-2017-01"

  # Default action: fixed response
  # Add listener rules to forward to target groups
  default_action {
    type = "fixed-response"
    
    fixed_response {
      content_type = "text/plain"
      message_body = "OK"
      status_code  = "200"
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

# ============================================================================
# OUTPUTS: ALB Details
# ============================================================================
# Use these to reference ALB in other files
