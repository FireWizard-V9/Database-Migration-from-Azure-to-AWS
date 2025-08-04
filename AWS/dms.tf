# Random ID to make IAM Role name unique
resource "random_id" "suffix" {
  byte_length = 4
}

# IAM Role for DMS
resource "aws_iam_role" "dms_role" {
  name = "dms-vpc-role-${random_id.suffix.hex}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "dms.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}

# IAM Role to allow DMS to write to DynamoDB
resource "aws_iam_role" "dms_dynamodb_role" {
  name = "dms-dynamodb-access-role-${random_id.suffix.hex}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "dms.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}

# Inline Policy for DynamoDB access
resource "aws_iam_role_policy" "dms_dynamodb_policy" {
  name = "dms-dynamodb-policy"
  role = aws_iam_role.dms_dynamodb_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "dynamodb:BatchWriteItem",
          "dynamodb:PutItem",
          "dynamodb:DescribeTable",
          "dynamodb:CreateTable",
          "dynamodb:UpdateTable"
        ],
        Resource = "arn:aws:dynamodb:us-east-1:891377097897:table/nosql_db"
      }
    ]
  })
}


# Attach DMS VPC Management Policy
resource "aws_iam_role_policy_attachment" "dms_policy" {
  role       = aws_iam_role.dms_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonDMSVPCManagementRole"
}

# Subnet Group for DMS - Now includes both subnets
resource "aws_dms_replication_subnet_group" "dms_subnet_group" {
  replication_subnet_group_id          = "dms-subnet-group"
  replication_subnet_group_description = "DMS subnet group"

  subnet_ids = [
    aws_subnet.public.id,
    aws_subnet.private.id  # ✅ included to meet DMS requirement (2 subnets)
  ]

  tags = {
    Name = "dms-subnet-group"
  }
}

# Security Group for EC2 and DMS
resource "aws_security_group" "app_sg" {
  name        = "app-security-group"
  description = "Allow SSH and outbound for EC2 and DMS"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "app-security-group"
  }
}

# DMS Replication Instance
resource "aws_dms_replication_instance" "dms_instance" {
  replication_instance_id        = "dms-replication-instance"
  replication_instance_class     = "dms.t3.micro"
  allocated_storage              = 10
  publicly_accessible            = true
  replication_subnet_group_id    = aws_dms_replication_subnet_group.dms_subnet_group.id
  vpc_security_group_ids         = [aws_security_group.app_sg.id]

  tags = {
    Name = "dms-instance"
  }
}
