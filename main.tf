# Main Terraform Configuration for AWS Lab 02

# ========================================
# SSH Key Pair
# ========================================
resource "aws_key_pair" "terraform_key" {
  key_name   = var.key_name
  public_key = file(var.public_key_path)

  tags = {
    Name = "${var.project_name}-key"
  }
}

# ========================================
# Security Groups
# ========================================
resource "aws_security_group" "web_sg" {
  name_prefix = "${var.project_name}-web-"
  description = "Security group for web servers"

  # SSH access
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
    description = "SSH access from my IP"
  }

  # HTTP access
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP access"
  }

  # HTTPS access
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS access"
  }

  # All outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound traffic"
  }

  tags = {
    Name = "${var.project_name}-web-sg"
  }
}

resource "aws_security_group" "db_sg" {
  name_prefix = "${var.project_name}-db-"
  description = "Security group for RDS database"

  # PostgreSQL access from web servers
  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
    description     = "PostgreSQL access from web servers"
  }

  # PostgreSQL access from my IP (for management)
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
    description = "PostgreSQL access from my IP"
  }

  tags = {
    Name = "${var.project_name}-db-sg"
  }
}

# ========================================
# EC2 Instances
# ========================================
resource "aws_instance" "web_servers" {
  count                  = var.instance_count
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name              = aws_key_pair.terraform_key.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  availability_zone      = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]

  # User data script to install basic packages
  user_data = <<-EOF
              #!/bin/bash
              apt-get update
              apt-get install -y nginx docker.io
              systemctl start nginx
              systemctl enable nginx
              systemctl start docker
              systemctl enable docker
              usermod -aG docker ubuntu
              
              # Create a simple index page
              echo "<h1>Web Server ${count.index + 1}</h1>" > /var/www/html/index.html
              echo "<p>Instance ID: $(curl -s http://169.254.169.254/latest/meta-data/instance-id)</p>" >> /var/www/html/index.html
              echo "<p>Availability Zone: $(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)</p>" >> /var/www/html/index.html
              EOF

  tags = {
    Name = "${var.project_name}-web-${count.index + 1}"
    Type = "WebServer"
  }
}

# ========================================
# S3 Bucket for Static Website
# ========================================
resource "aws_s3_bucket" "website_bucket" {
  bucket = var.s3_bucket_name

  tags = {
    Name = "${var.project_name}-website-bucket"
  }
}

resource "aws_s3_bucket_public_access_block" "website_bucket_pab" {
  bucket = aws_s3_bucket.website_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_website_configuration" "website_bucket_config" {
  bucket = aws_s3_bucket.website_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

resource "aws_s3_bucket_policy" "website_bucket_policy" {
  bucket = aws_s3_bucket.website_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.website_bucket.arn}/*"
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.website_bucket_pab]
}

# Upload index.html to S3
resource "aws_s3_object" "index_html" {
  bucket       = aws_s3_bucket.website_bucket.id
  key          = "index.html"
  content_type = "text/html"
  content = <<-EOF
<!DOCTYPE html>
<html>
<head>
    <title>${var.project_name} - Static Website</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background-color: #f0f0f0; }
        .container { max-width: 800px; margin: 0 auto; background: white; padding: 20px; border-radius: 8px; }
        h1 { color: #333; text-align: center; }
        .info { background: #e7f3ff; padding: 15px; border-radius: 5px; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 Terraform AWS Lab 02</h1>
        <div class="info">
            <h3>Project Information:</h3>
            <p><strong>Project:</strong> ${var.project_name}</p>
            <p><strong>Environment:</strong> ${var.environment}</p>
            <p><strong>Bucket:</strong> ${var.s3_bucket_name}</p>
            <p><strong>Created:</strong> $(date)</p>
        </div>
        <h3>✅ Successfully deployed with Terraform!</h3>
        <p>This static website is hosted on Amazon S3 and configured using Terraform Infrastructure as Code.</p>
        
        <h3>🏗️ Infrastructure Components:</h3>
        <ul>
            <li>EC2 Instances with Ubuntu</li>
            <li>S3 Bucket for static website hosting</li>
            <li>ECR Repository for Docker images</li>
            <li>RDS PostgreSQL Database</li>
            <li>IAM Users and Policies</li>
            <li>Security Groups for network access</li>
        </ul>
    </div>
</body>
</html>
EOF

  tags = {
    Name = "${var.project_name}-index-html"
  }
}

# ========================================
# ECR Repository
# ========================================
resource "aws_ecr_repository" "app_repository" {
  name                 = var.ecr_repository_name
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "${var.project_name}-ecr-repo"
  }
}

resource "aws_ecr_lifecycle_policy" "app_repository_policy" {
  repository = aws_ecr_repository.app_repository.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 10 images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

# ========================================
# RDS PostgreSQL Database
# ========================================
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = data.aws_subnets.default.ids

  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}

resource "aws_db_instance" "postgresql_db" {
  identifier     = "${var.project_name}-postgresql"
  engine         = "postgres"
  engine_version = "15.4"
  instance_class = "db.t3.micro"
  
  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp2"
  storage_encrypted     = true
  
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = 5432
  
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name
  
  backup_retention_period = 7
  backup_window          = "03:00-04:00"
  maintenance_window     = "sun:04:00-sun:05:00"
  
  skip_final_snapshot = true
  deletion_protection = false
  
  tags = {
    Name = "${var.project_name}-postgresql"
  }
}

# ========================================
# IAM User and Policies
# ========================================
resource "aws_iam_user" "student_user" {
  name = "student"
  path = "/"

  tags = {
    Name = "${var.project_name}-student-user"
  }
}

resource "aws_iam_access_key" "student_access_key" {
  user = aws_iam_user.student_user.name
}

resource "aws_iam_user_policy_attachment" "student_s3_readonly" {
  user       = aws_iam_user.student_user.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# Custom policy for ECR access
resource "aws_iam_policy" "ecr_access_policy" {
  name        = "${var.project_name}-ecr-access"
  description = "Policy for ECR access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_user_policy_attachment" "student_ecr_access" {
  user       = aws_iam_user.student_user.name
  policy_arn = aws_iam_policy.ecr_access_policy.arn
}

# ========================================
# Data Sources
# ========================================
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}