# Makefile for Terraform AWS Lab 02
# Usage: make <target>

.PHONY: help init plan apply destroy clean validate fmt check status outputs ssh-commands

# Default target
help:
	@echo "🚀 Terraform AWS Lab 02 - Available Commands:"
	@echo ""
	@echo "📋 Setup Commands:"
	@echo "  make init      - Initialize Terraform"
	@echo "  make validate  - Validate Terraform configuration"
	@echo "  make fmt       - Format Terraform files"
	@echo ""
	@echo "🏗️  Deployment Commands:"
	@echo "  make plan      - Show deployment plan"
	@echo "  make apply     - Deploy infrastructure"
	@echo "  make destroy   - Destroy all resources"
	@echo ""
	@echo "📊 Information Commands:"
	@echo "  make status    - Show current state"
	@echo "  make outputs   - Show all outputs"
	@echo "  make ssh-commands - Show SSH connection commands"
	@echo ""
	@echo "🧹 Maintenance Commands:"
	@echo "  make clean     - Clean Terraform cache"
	@echo "  make check     - Run all checks (validate + fmt)"
	@echo ""
	@echo "💡 Example workflow:"
	@echo "  1. make init"
	@echo "  2. make check"
	@echo "  3. make plan"
	@echo "  4. make apply"
	@echo "  5. make outputs"
	@echo ""

# Initialize Terraform
init:
	@echo "🔧 Initializing Terraform..."
	terraform init
	@echo "✅ Terraform initialized successfully!"

# Validate configuration
validate:
	@echo "🔍 Validating Terraform configuration..."
	terraform validate
	@echo "✅ Configuration is valid!"

# Format Terraform files
fmt:
	@echo "📝 Formatting Terraform files..."
	terraform fmt -recursive
	@echo "✅ Files formatted successfully!"

# Run all checks
check: validate fmt
	@echo "✅ All checks completed successfully!"

# Show deployment plan
plan:
	@echo "📋 Generating deployment plan..."
	terraform plan

# Deploy infrastructure
apply:
	@echo "🚀 Deploying infrastructure..."
	@echo "⚠️  This will create AWS resources that may incur charges!"
	@read -p "Are you sure you want to continue? (y/N): " confirm && [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]
	terraform apply
	@echo "✅ Infrastructure deployed successfully!"
	@echo ""
	@echo "📊 Quick Info:"
	@make outputs

# Deploy without confirmation (use with caution)
apply-auto:
	@echo "🚀 Deploying infrastructure (auto-approved)..."
	terraform apply -auto-approve
	@echo "✅ Infrastructure deployed successfully!"

# Destroy infrastructure
destroy:
	@echo "💥 Destroying infrastructure..."
	@echo "⚠️  This will permanently delete all AWS resources!"
	@read -p "Are you sure you want to destroy everything? (y/N): " confirm && [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]
	terraform destroy
	@echo "✅ Infrastructure destroyed successfully!"

# Destroy without confirmation (use with extreme caution)
destroy-auto:
	@echo "💥 Destroying infrastructure (auto-approved)..."
	terraform destroy -auto-approve
	@echo "✅ Infrastructure destroyed successfully!"

# Show current state
status:
	@echo "📊 Current Terraform State:"
	@echo ""
	@echo "📁 Workspace: $$(terraform workspace show)"
	@echo "📋 State: $$(terraform state list | wc -l) resources"
	@echo ""
	@echo "🏗️  Resources:"
	terraform state list

# Show all outputs
outputs:
	@echo "📊 Terraform Outputs:"
	@echo ""
	terraform output

# Show specific outputs
ec2-ips:
	@echo "🖥️  EC2 Public IPs:"
	terraform output ec2_public_ips

s3-url:
	@echo "🌐 S3 Website URL:"
	terraform output s3_website_url

rds-endpoint:
	@echo "🗄️  RDS Endpoint:"
	terraform output rds_endpoint

ecr-url:
	@echo "🐳 ECR Repository URL:"
	terraform output ecr_repository_url

# Show SSH connection commands
ssh-commands:
	@echo "🔑 SSH Connection Commands:"
	@echo ""
	terraform output ssh_connection_commands

# Clean Terraform cache and state
clean:
	@echo "🧹 Cleaning Terraform cache..."
	rm -rf .terraform
	rm -f .terraform.lock.hcl
	@echo "⚠️  Note: This will require 'make init' before next use"
	@echo "✅ Cache cleaned successfully!"

# Clean everything including state (DANGEROUS)
clean-all:
	@echo "💥 Cleaning everything including state files..."
	@echo "⚠️  WARNING: This will delete your Terraform state!"
	@read -p "Are you sure? This cannot be undone! (y/N): " confirm && [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]
	rm -rf .terraform
	rm -f .terraform.lock.hcl
	rm -f terraform.tfstate*
	@echo "✅ Everything cleaned!"

# Show AWS resources (requires AWS CLI)
aws-status:
	@echo "☁️  AWS Resources Status:"
	@echo ""
	@echo "🖥️  EC2 Instances:"
	aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PublicIpAddress,Tags[?Key==`Name`].Value|[0]]' --output table
	@echo ""
	@echo "🪣 S3 Buckets:"
	aws s3 ls
	@echo ""
	@echo "🗄️  RDS Instances:"
	aws rds describe-db-instances --query 'DBInstances[*].[DBInstanceIdentifier,DBInstanceStatus,Endpoint.Address]' --output table

# Test deployed services
test:
	@echo "🧪 Testing deployed services..."
	@echo ""
	@echo "🌐 Testing S3 Website:"
	curl -s -o /dev/null -w "Status: %{http_code}\n" $$(terraform output -raw s3_website_url) || echo "❌ S3 website not accessible"
	@echo ""
	@echo "🖥️  Testing EC2 Web Servers:"
	@for ip in $$(terraform output -json ec2_public_ips | jq -r '.[]'); do \
		echo "Testing $$ip..."; \
		curl -s -o /dev/null -w "Status: %{http_code}\n" http://$$ip || echo "❌ $$ip not accessible"; \
	done

# Quick deployment (init + plan + apply)
quick-deploy: init check plan apply
	@echo "🎉 Quick deployment completed!"

# Full cleanup and redeploy
redeploy: destroy-auto clean init apply-auto
	@echo "🔄 Redeployment completed!"

# Show cost estimation (requires infracost)
cost:
	@echo "💰 Cost Estimation:"
	infracost breakdown --path . || echo "❌ infracost not installed. Install from: https://www.infracost.io/docs/"

# Generate documentation
docs:
	@echo "📚 Generating documentation..."
	terraform-docs markdown table --output-file TERRAFORM.md . || echo "❌ terraform-docs not installed"
	@echo "✅ Documentation generated in TERRAFORM.md"

# Security scan
security:
	@echo "🔒 Running security scan..."
	tfsec . || echo "❌ tfsec not installed. Install from: https://github.com/aquasecurity/tfsec"

# Show version information
version:
	@echo "📋 Version Information:"
	@echo "Terraform: $$(terraform version -json | jq -r '.terraform_version')"
	@echo "AWS CLI: $$(aws --version)"
	@echo "Make: $$(make --version | head -1)"

# Emergency stop (for long-running applies)
stop:
	@echo "🛑 Attempting to stop Terraform operations..."
	@pkill -f terraform || echo "No Terraform processes found"
	@echo "✅ Stop command executed"