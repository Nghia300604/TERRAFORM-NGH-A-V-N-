# LAB 02 - Terraform trên AWS 🚀

## 🎯 Mục tiêu
Sử dụng Terraform để tự động hóa việc tạo và quản lý tài nguyên trên AWS, bao gồm:
- **EC2** (máy chủ Ubuntu)
- **S3** (bộ nhớ và hosting website tĩnh)
- **ECR** (kho Docker images)
- **RDS** (cơ sở dữ liệu PostgreSQL)
- **IAM** (người dùng và phân quyền)
- **Security Groups** (tường lửa)

## 📋 Yêu cầu hệ thống

### 1. Cài đặt Terraform
```bash
# Windows (sử dụng Chocolatey)
choco install terraform

# macOS (sử dụng Homebrew)
brew install terraform

# Linux (Ubuntu/Debian)
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform
```

### 2. Cài đặt AWS CLI
```bash
# Windows
winget install Amazon.AWSCLI

# macOS
brew install awscli

# Linux
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
```

### 3. Cài đặt Docker (cho ECR)
- Tải và cài đặt Docker Desktop từ: https://www.docker.com/products/docker-desktop

## 🔧 PHẦN 1: Cấu hình ban đầu

### 1. Tạo AWS Access Keys
1. Đăng nhập AWS Console
2. Vào **IAM** → **Users** → **Your User** → **Security credentials**
3. Tạo **Access Key** mới
4. Lưu lại **Access Key ID** và **Secret Access Key**

### 2. Tạo SSH Key Pair
```bash
# Tạo SSH key pair
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa

# Xem public key
cat ~/.ssh/id_rsa.pub
```

### 3. Lấy IP công khai của bạn
```bash
# Lấy IP công khai
curl ifconfig.me
```

### 4. Cấu hình Terraform
```bash
# Copy file cấu hình mẫu
cp terraform.tfvars.example terraform.tfvars

# Chỉnh sửa terraform.tfvars với thông tin thực của bạn
nano terraform.tfvars
```

**Nội dung terraform.tfvars:**
```hcl
aws_access_key = "AKIA..."
aws_secret_key = "your-secret-key"
aws_region     = "us-east-1"

key_name        = "terraform-key"
public_key_path = "~/.ssh/id_rsa.pub"
my_ip          = "203.0.113.1/32"  # Thay bằng IP của bạn

instance_count = 2
instance_type  = "t2.micro"

s3_bucket_name = "my-unique-bucket-name-12345"  # Phải là tên duy nhất

ecr_repository_name = "my-app-repo"

db_name     = "myappdb"
db_username = "admin"
db_password = "SecurePassword123!"  # Sử dụng mật khẩu mạnh

environment  = "dev"
project_name = "terraform-lab02"
```

## 🖥️ PHẦN 2: Triển khai Infrastructure

### 1. Khởi tạo Terraform
```bash
# Khởi tạo Terraform
terraform init
```

### 2. Kiểm tra kế hoạch
```bash
# Xem kế hoạch triển khai
terraform plan
```

### 3. Triển khai tài nguyên
```bash
# Triển khai tất cả tài nguyên
terraform apply

# Hoặc tự động approve
terraform apply -auto-approve
```

### 4. Xem thông tin đã tạo
```bash
# Xem tất cả outputs
terraform output

# Xem output cụ thể
terraform output ec2_public_ips
terraform output s3_website_url
terraform output rds_endpoint
```

## 🌐 PHẦN 3: Sử dụng các dịch vụ

### 1. Kết nối SSH đến EC2
```bash
# Lấy lệnh SSH
terraform output ssh_connection_commands

# Kết nối đến instance đầu tiên
ssh -i ~/.ssh/id_rsa ubuntu@<PUBLIC_IP>
```

### 2. Truy cập S3 Website
```bash
# Lấy URL website
terraform output s3_website_url

# Mở trong browser
open $(terraform output -raw s3_website_url)
```

### 3. Sử dụng ECR Repository
```bash
# Lấy lệnh login ECR
terraform output ecr_login_command

# Login vào ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <ECR_URL>

# Build và push image
docker build -t my-app .
docker tag my-app:latest <ECR_URL>:latest
docker push <ECR_URL>:latest
```

### 4. Kết nối PostgreSQL Database
```bash
# Cài đặt PostgreSQL client
sudo apt install postgresql-client  # Ubuntu
brew install postgresql             # macOS

# Kết nối database
psql -h <RDS_ENDPOINT> -p 5432 -U admin -d myappdb
```

### 5. Sử dụng IAM User Student
```bash
# Lấy credentials của student user
terraform output student_access_key_id
terraform output student_secret_access_key

# Cấu hình AWS CLI với student user
aws configure --profile student
# Nhập Access Key ID và Secret Access Key

# Test quyền S3 ReadOnly
aws s3 ls --profile student
```

## 📊 Cấu trúc tài nguyên được tạo

```
AWS Infrastructure
├── EC2 Instances (2)
│   ├── Ubuntu 22.04 LTS
│   ├── Nginx web server
│   ├── Docker installed
│   └── Security Group (SSH, HTTP, HTTPS)
├── S3 Bucket
│   ├── Static website hosting
│   ├── Public read access
│   └── index.html uploaded
├── ECR Repository
│   ├── Docker image storage
│   └── Lifecycle policy (keep 10 images)
├── RDS PostgreSQL
│   ├── db.t3.micro instance
│   ├── 20GB storage
│   └── Security Group (port 5432)
├── IAM User "student"
│   ├── S3 ReadOnly access
│   ├── ECR access
│   └── Access keys generated
└── Security Groups
    ├── Web SG (22, 80, 443)
    └── DB SG (5432)
```

## 🔍 Kiểm tra và xác minh

### 1. Kiểm tra EC2 instances
```bash
# Xem danh sách instances
aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PublicIpAddress]' --output table

# Test web server
curl http://<PUBLIC_IP>
```

### 2. Kiểm tra S3 website
```bash
# Test website
curl $(terraform output -raw s3_website_url)
```

### 3. Kiểm tra ECR repository
```bash
# Xem repositories
aws ecr describe-repositories
```

### 4. Kiểm tra RDS database
```bash
# Xem RDS instances
aws rds describe-db-instances --query 'DBInstances[*].[DBInstanceIdentifier,DBInstanceStatus,Endpoint.Address]' --output table
```

## 🧹 Dọn dẹp tài nguyên

```bash
# Xóa tất cả tài nguyên
terraform destroy

# Hoặc tự động approve
terraform destroy -auto-approve

# Xóa state files (nếu cần)
rm -rf .terraform
rm terraform.tfstate*
```

## 🚨 Troubleshooting

### Lỗi thường gặp:

1. **S3 bucket name already exists**
   ```bash
   # Thay đổi tên bucket trong terraform.tfvars
   s3_bucket_name = "my-unique-bucket-name-$(date +%s)"
   ```

2. **SSH key not found**
   ```bash
   # Kiểm tra đường dẫn SSH key
   ls -la ~/.ssh/id_rsa.pub
   ```

3. **AWS credentials invalid**
   ```bash
   # Test AWS credentials
   aws sts get-caller-identity
   ```

4. **RDS creation timeout**
   ```bash
   # Tăng timeout trong provider.tf
   # Hoặc sử dụng instance class lớn hơn
   ```

## 📚 Tài liệu tham khảo

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS CLI Documentation](https://docs.aws.amazon.com/cli/)
- [Docker Documentation](https://docs.docker.com/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)

## 🎉 Hoàn thành LAB

Sau khi hoàn thành LAB này, bạn đã:
- ✅ Tạo và quản lý EC2 instances với Terraform
- ✅ Thiết lập S3 bucket cho static website hosting
- ✅ Tạo ECR repository cho Docker images
- ✅ Triển khai RDS PostgreSQL database
- ✅ Cấu hình IAM users và policies
- ✅ Thiết lập Security Groups cho network security
- ✅ Sử dụng Terraform outputs để lấy thông tin
- ✅ Hiểu cách sử dụng variables và data sources

**Chúc mừng! Bạn đã hoàn thành LAB 02 - Terraform trên AWS! 🎊**