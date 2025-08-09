# Terraform Outputs for AWS Lab 02

# ========================================
# EC2 Instance Outputs
# ========================================
output "ec2_instance_ids" {
  description = "IDs of the EC2 instances"
  value       = aws_instance.web_servers[*].id
}

output "ec2_public_ips" {
  description = "Public IP addresses of the EC2 instances"
  value       = aws_instance.web_servers[*].public_ip
}

output "ec2_private_ips" {
  description = "Private IP addresses of the EC2 instances"
  value       = aws_instance.web_servers[*].private_ip
}

output "ec2_public_dns" {
  description = "Public DNS names of the EC2 instances"
  value       = aws_instance.web_servers[*].public_dns
}

output "ssh_connection_commands" {
  description = "SSH commands to connect to EC2 instances"
  value = [
    for i, instance in aws_instance.web_servers : 
    "ssh -i ~/.ssh/id_rsa ubuntu@${instance.public_ip}"
  ]
}

# ========================================
# S3 Bucket Outputs
# ========================================
output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.website_bucket.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.website_bucket.arn
}

output "s3_website_endpoint" {
  description = "Website endpoint for S3 bucket"
  value       = aws_s3_bucket_website_configuration.website_bucket_config.website_endpoint
}

output "s3_website_url" {
  description = "Complete website URL"
  value       = "http://${aws_s3_bucket_website_configuration.website_bucket_config.website_endpoint}"
}

# ========================================
# ECR Repository Outputs
# ========================================
output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = aws_ecr_repository.app_repository.repository_url
}

output "ecr_repository_arn" {
  description = "ARN of the ECR repository"
  value       = aws_ecr_repository.app_repository.arn
}

output "ecr_login_command" {
  description = "Command to login to ECR"
  value       = "aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.app_repository.repository_url}"
}

output "docker_build_and_push_commands" {
  description = "Commands to build and push Docker image to ECR"
  value = [
    "# Build your Docker image",
    "docker build -t ${var.ecr_repository_name} .",
    "# Tag the image",
    "docker tag ${var.ecr_repository_name}:latest ${aws_ecr_repository.app_repository.repository_url}:latest",
    "# Login to ECR",
    "aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.app_repository.repository_url}",
    "# Push the image",
    "docker push ${aws_ecr_repository.app_repository.repository_url}:latest"
  ]
}

# ========================================
# RDS Database Outputs
# ========================================
output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.postgresql_db.endpoint
}

output "rds_port" {
  description = "RDS instance port"
  value       = aws_db_instance.postgresql_db.port
}

output "rds_database_name" {
  description = "RDS database name"
  value       = aws_db_instance.postgresql_db.db_name
}

output "rds_username" {
  description = "RDS master username"
  value       = aws_db_instance.postgresql_db.username
  sensitive   = true
}

output "database_connection_string" {
  description = "PostgreSQL connection string"
  value       = "postgresql://${aws_db_instance.postgresql_db.username}:[PASSWORD]@${aws_db_instance.postgresql_db.endpoint}:${aws_db_instance.postgresql_db.port}/${aws_db_instance.postgresql_db.db_name}"
  sensitive   = true
}

output "psql_connection_command" {
  description = "Command to connect to PostgreSQL database"
  value       = "psql -h ${aws_db_instance.postgresql_db.endpoint} -p ${aws_db_instance.postgresql_db.port} -U ${aws_db_instance.postgresql_db.username} -d ${aws_db_instance.postgresql_db.db_name}"
  sensitive   = true
}

# ========================================
# IAM User Outputs
# ========================================
output "iam_user_name" {
  description = "IAM user name"
  value       = aws_iam_user.student_user.name
}

output "iam_user_arn" {
  description = "IAM user ARN"
  value       = aws_iam_user.student_user.arn
}

output "student_access_key_id" {
  description = "Access key ID for student user"
  value       = aws_iam_access_key.student_access_key.id
  sensitive   = true
}

output "student_secret_access_key" {
  description = "Secret access key for student user"
  value       = aws_iam_access_key.student_access_key.secret
  sensitive   = true
}

# ========================================
# Security Group Outputs
# ========================================
output "web_security_group_id" {
  description = "ID of the web security group"
  value       = aws_security_group.web_sg.id
}

output "db_security_group_id" {
  description = "ID of the database security group"
  value       = aws_security_group.db_sg.id
}

# ========================================
# General Information
# ========================================
output "aws_region" {
  description = "AWS region used"
  value       = var.aws_region
}

output "aws_account_id" {
  description = "AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "availability_zones" {
  description = "Available AZs in the region"
  value       = data.aws_availability_zones.available.names
}

output "project_summary" {
  description = "Summary of created resources"
  value = {
    project_name     = var.project_name
    environment      = var.environment
    ec2_count       = var.instance_count
    s3_bucket       = aws_s3_bucket.website_bucket.id
    ecr_repository  = aws_ecr_repository.app_repository.name
    rds_instance    = aws_db_instance.postgresql_db.identifier
    iam_user        = aws_iam_user.student_user.name
  }
}