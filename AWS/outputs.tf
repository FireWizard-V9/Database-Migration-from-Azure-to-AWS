output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.application2.public_ip
}

output "dynamodb_table" {
  description = "Name of the DynamoDB table"
  value       = aws_dynamodb_table.nosql_db.name
}
