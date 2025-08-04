# --------------------------------------
# Key Pair for EC2 SSH Access
# --------------------------------------
resource "aws_key_pair" "my_key" {
  key_name   = "my_key_pair"
  public_key = file("id_ed25519.pub")
}

# --------------------------------------
# IAM Role for EC2 to access DynamoDB
# --------------------------------------
resource "aws_iam_role" "ec2_dynamodb_role" {
  name = "ec2-dynamodb-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# --------------------------------------
# Attach AWS managed DynamoDB policy
# --------------------------------------
resource "aws_iam_role_policy_attachment" "dynamodb_access" {
  role       = aws_iam_role.ec2_dynamodb_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
}

# --------------------------------------
# IAM Instance Profile for EC2 to use the IAM Role
# --------------------------------------
resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "ec2-instance-profile"
  role = aws_iam_role.ec2_dynamodb_role.name
}

# --------------------------------------
# EC2 Instance to access DynamoDB
# --------------------------------------
resource "aws_instance" "application2" {
  ami                         = var.ec2_ami
  instance_type               = var.aws_ec2_instance_type
  subnet_id                   = aws_subnet.public.id
  key_name                    = aws_key_pair.my_key.key_name
  associate_public_ip_address = true
  iam_instance_profile        = aws_iam_instance_profile.ec2_instance_profile.name

  root_block_device {
    volume_size = var.ebs_volume_size
    volume_type = "gp2"
  }

  instance_market_options {
    market_type = "spot"
    spot_options {
      spot_instance_type             = "one-time"
      instance_interruption_behavior = "terminate"
    }
  }

  tags = {
    Name = "Application2"
  }
}
