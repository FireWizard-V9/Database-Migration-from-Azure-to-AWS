variable "region" {
    default = "us-east-1"
}

variable "aws_dynamodb_table" {
  default = "nosql_db"
}

variable "key_pair" {
    default = "public_key"
    type = string
}

variable "aws_ec2_instance_type" {
    default= "t2.micro"
    type = string
}

variable "ec2_ami" {
    default = "ami-020cba7c55df1f615"
    type = string
}

variable "ebs_volume_size" {
    default = 8
    type = number
}
