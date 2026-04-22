# IAM Role
resource "aws_iam_role" "this" {
  name               = var.role_name
  assume_role_policy = var.assume_role_policy

  max_session_duration = var.max_session_duration

  tags = merge(
    var.tags,
    { Name = var.role_name }
  )
}

# Attach managed policies
resource "aws_iam_role_policy_attachment" "this" {
  for_each = toset(var.managed_policies)

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

# Attach inline policies
resource "aws_iam_role_policy" "this" {
  for_each = var.inline_policies

  name   = each.key
  role   = aws_iam_role.this.id
  policy = each.value
}

# Instance profile (optional, useful for EC2 roles)
resource "aws_iam_instance_profile" "this" {
  count = contains(split(":", var.assume_role_policy), "ec2.amazonaws.com") ? 1 : 0
  name  = "${var.role_name}-profile"
  role  = aws_iam_role.this.name
}
