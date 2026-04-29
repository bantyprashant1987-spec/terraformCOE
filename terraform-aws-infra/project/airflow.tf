# ============================================================================
# AIRFLOW - Airflow Service Configuration
# ============================================================================
# Creates Airflow instances in private subnets and maps them to ALB
#
# ARCHITECTURE:
#   Internet → ALB (public) → Target Group → Airflow (private)
#
# USAGE:
#   - Edit dev.tfvars: enable_airflow = true/false
#   - Edit dev.tfvars: airflow_instance_count = 2 (number of instances)
#   - Edit dev.tfvars: airflow_instance_type = "t3.medium" (size)
#   - Edit dev.tfvars: airflow_port = 8080 (default Airflow port)

# ============================================================================
# SECURITY GROUP: Airflow
# ============================================================================
# Allows inbound traffic ONLY from ALB on port 8080

resource "aws_security_group" "airflow" {
  count       = var.enable_airflow ? 1 : 0
  name        = "${local.name_prefix}-airflow-sg"
  description = "Security group for Airflow - allows traffic from ALB only"
  vpc_id      = module.vpc.vpc_id

  # Allow Airflow port from ALB security group only (NOT from internet!)
  ingress {
    from_port       = var.airflow_port
    to_port         = var.airflow_port
    protocol        = "tcp"
    security_groups = var.enable_alb ? [aws_security_group.alb[0].id] : []
    description     = "Airflow from ALB"
  }

  # Allow all outbound traffic (for external connectivity)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound traffic"
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${local.name_prefix}-airflow-sg"
    }
  )
}

# ============================================================================
# TARGET GROUP: Airflow
# ============================================================================
# Routes ALB traffic to Airflow instances on port 8080
# Health checks via /health endpoint

resource "aws_lb_target_group" "airflow" {
  count       = var.enable_airflow && var.enable_alb ? 1 : 0
  name        = "${local.name_prefix}-airflow"
  port        = var.airflow_port           # Usually 8080
  protocol    = "HTTP"
  vpc_id      = module.vpc.vpc_id

  # Health check configuration
  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/health"        # Airflow health endpoint
    matcher             = "200"
    protocol            = "HTTP"
  }

  # Stickiness: keep requests from same user on same instance
  stickiness {
    type            = "lb_cookie"
    enabled         = true
    cookie_duration = 86400
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${local.name_prefix}-airflow-tg"
    }
  )
}

# ============================================================================
# ALB LISTENER RULE: Route to Airflow
# ============================================================================
# Routes HTTP traffic to Airflow target group
# Rule: If path is "/" → forward to Airflow

resource "aws_lb_listener_rule" "airflow_http" {
  count            = var.enable_airflow && var.enable_alb ? 1 : 0
  listener_arn     = aws_lb_listener.http[0].arn
  priority         = 1

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.airflow[0].arn
  }

  condition {
    path_pattern {
      values = ["/"]
    }
  }
}

# ============================================================================
# ALB LISTENER RULE: Route to Airflow (HTTPS)
# ============================================================================
# Routes HTTPS traffic to Airflow target group (if HTTPS enabled)

resource "aws_lb_listener_rule" "airflow_https" {
  count            = var.enable_airflow && var.enable_alb && var.acm_certificate_arn != "" ? 1 : 0
  listener_arn     = aws_lb_listener.https[0].arn
  priority         = 1

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.airflow[0].arn
  }

  condition {
    path_pattern {
      values = ["/"]
    }
  }
}

# ============================================================================
# EC2 INSTANCES: Airflow
# ============================================================================
# Creates Airflow instances in private subnets

resource "aws_instance" "airflow" {
  count                = var.enable_airflow ? var.airflow_instance_count : 0
  ami                  = data.aws_ami.amazon_linux_2.id
  instance_type        = var.airflow_instance_type
  
  # Place in private subnets (round-robin across AZs)
  subnet_id            = module.vpc.private_subnet_ids[count.index % length(module.vpc.private_subnet_ids)]
  security_groups      = var.enable_airflow ? [aws_security_group.airflow[0].id] : []
  iam_instance_profile = var.enable_airflow ? aws_iam_instance_profile.airflow[0].name : ""

  # Install and start Airflow
  user_data = base64encode(templatefile("${path.module}/scripts/airflow_setup.sh", {
    airflow_port = var.airflow_port
  }))

  tags = merge(
    var.common_tags,
    {
      Name = "${local.name_prefix}-airflow-${count.index + 1}"
      Role = "Airflow"
    }
  )

  depends_on = [aws_security_group.airflow]
}

# ============================================================================
# MAPPING: Register Airflow Instances to Target Group
# ============================================================================
# This connects private Airflow instances to public ALB!
# Traffic flow: Internet → ALB (port 80) → Target Group → Airflow (port 8080)

resource "aws_lb_target_group_attachment" "airflow" {
  count            = var.enable_airflow && var.enable_alb ? var.airflow_instance_count : 0
  target_group_arn = aws_lb_target_group.airflow[0].arn
  target_id        = aws_instance.airflow[count.index].id
  port             = var.airflow_port
}

# ============================================================================
# IAM ROLE: Airflow
# ============================================================================
# Permissions for Airflow instances to access AWS services

resource "aws_iam_role" "airflow" {
  count = var.enable_airflow ? 1 : 0
  name  = "${local.name_prefix}-airflow-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.common_tags
}

# Attach basic policy for SSM access (for debugging)
resource "aws_iam_role_policy_attachment" "airflow_ssm" {
  count      = var.enable_airflow ? 1 : 0
  role       = aws_iam_role.airflow[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Create instance profile
resource "aws_iam_instance_profile" "airflow" {
  count = var.enable_airflow ? 1 : 0
  name  = "${local.name_prefix}-airflow-profile"
  role  = aws_iam_role.airflow[0].name
}

# ============================================================================
# DATA: AMI Lookup
# ============================================================================
# Finds latest Amazon Linux 2 AMI

data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ============================================================================
# OUTPUTS: Airflow Details
# ============================================================================
