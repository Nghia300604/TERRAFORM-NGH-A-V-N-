# Setup script for Terraform AWS Lab 02
# This script helps set up the environment for the Terraform AWS Lab

# Function to check if a command exists
function Test-CommandExists {
    param ($command)
    $oldPreference = $ErrorActionPreference
    $ErrorActionPreference = 'stop'
    try {
        if (Get-Command $command) { return $true }
    } catch {
        return $false
    } finally {
        $ErrorActionPreference = $oldPreference
    }
}

# Function to display colored messages
function Write-ColorOutput {
    param (
        [Parameter(Mandatory = $true)]
        [string]$Message,
        
        [Parameter(Mandatory = $false)]
        [string]$ForegroundColor = "White"
    )
    
    Write-Host $Message -ForegroundColor $ForegroundColor
}

# Display header
Write-ColorOutput "\n========================================" "Cyan"
Write-ColorOutput "   🚀 Terraform AWS Lab 02 - Setup   " "Cyan"
Write-ColorOutput "========================================\n" "Cyan"

# Check for Terraform installation
Write-ColorOutput "🔍 Checking for Terraform installation..." "Yellow"
if (Test-CommandExists terraform) {
    $terraformVersion = terraform version | Select-String -Pattern "Terraform v\d+\.\d+\.\d+" | ForEach-Object { $_.Matches[0].Value }
    Write-ColorOutput "✅ Terraform is installed: $terraformVersion" "Green"
} else {
    Write-ColorOutput "❌ Terraform is not installed!" "Red"
    Write-ColorOutput "📥 Please install Terraform using one of these methods:" "Yellow"
    Write-ColorOutput "   - Chocolatey: choco install terraform" "White"
    Write-ColorOutput "   - Direct download: https://www.terraform.io/downloads.html" "White"
    Write-ColorOutput "   - Winget: winget install Hashicorp.Terraform" "White"
}

# Check for AWS CLI installation
Write-ColorOutput "\n🔍 Checking for AWS CLI installation..." "Yellow"
if (Test-CommandExists aws) {
    $awsVersion = aws --version
    Write-ColorOutput "✅ AWS CLI is installed: $awsVersion" "Green"
    
    # Check AWS configuration
    Write-ColorOutput "\n🔍 Checking AWS configuration..." "Yellow"
    try {
        $awsIdentity = aws sts get-caller-identity 2>$null
        if ($awsIdentity) {
            Write-ColorOutput "✅ AWS credentials are configured" "Green"
        } else {
            Write-ColorOutput "⚠️ AWS credentials may not be properly configured" "Yellow"
        }
    } catch {
        Write-ColorOutput "⚠️ AWS credentials are not configured" "Yellow"
        Write-ColorOutput "📝 Please configure AWS credentials using: aws configure" "White"
    }
} else {
    Write-ColorOutput "❌ AWS CLI is not installed!" "Red"
    Write-ColorOutput "📥 Please install AWS CLI using one of these methods:" "Yellow"
    Write-ColorOutput "   - Direct download: https://aws.amazon.com/cli/" "White"
    Write-ColorOutput "   - Winget: winget install Amazon.AWSCLI" "White"
}

# Check for SSH key
Write-ColorOutput "\n🔍 Checking for SSH key..." "Yellow"
$sshKeyPath = "$env:USERPROFILE\.ssh\id_rsa.pub"
if (Test-Path $sshKeyPath) {
    Write-ColorOutput "✅ SSH key found at: $sshKeyPath" "Green"
} else {
    Write-ColorOutput "⚠️ SSH key not found at default location" "Yellow"
    Write-ColorOutput "📝 You can generate an SSH key using: ssh-keygen -t rsa -b 4096" "White"
}

# Check for terraform.tfvars file
Write-ColorOutput "\n🔍 Checking for terraform.tfvars file..." "Yellow"
if (Test-Path "terraform.tfvars") {
    Write-ColorOutput "✅ terraform.tfvars file found" "Green"
} else {
    Write-ColorOutput "⚠️ terraform.tfvars file not found" "Yellow"
    Write-ColorOutput "📝 Please create terraform.tfvars from terraform.tfvars.example" "White"
    
    # Check if example file exists and copy it
    if (Test-Path "terraform.tfvars.example") {
        Write-ColorOutput "\n📋 Would you like to create terraform.tfvars from the example file? (y/n)" "Cyan"
        $response = Read-Host
        if ($response -eq "y" -or $response -eq "Y") {
            Copy-Item "terraform.tfvars.example" "terraform.tfvars"
            Write-ColorOutput "✅ Created terraform.tfvars from example file" "Green"
            Write-ColorOutput "⚠️ Please edit terraform.tfvars with your actual values" "Yellow"
        }
    }
}

# Check for Docker installation (for ECR)
Write-ColorOutput "\n🔍 Checking for Docker installation..." "Yellow"
if (Test-CommandExists docker) {
    try {
        $dockerVersion = docker --version
        Write-ColorOutput "✅ Docker is installed: $dockerVersion" "Green"
    } catch {
        Write-ColorOutput "⚠️ Docker is installed but may not be running" "Yellow"
    }
} else {
    Write-ColorOutput "⚠️ Docker is not installed" "Yellow"
    Write-ColorOutput "📝 Docker is recommended for working with ECR" "White"
    Write-ColorOutput "📥 Download from: https://www.docker.com/products/docker-desktop" "White"
}

# Check for PostgreSQL client (for RDS)
Write-ColorOutput "\n🔍 Checking for PostgreSQL client..." "Yellow"
if (Test-CommandExists psql) {
    $psqlVersion = psql --version
    Write-ColorOutput "✅ PostgreSQL client is installed: $psqlVersion" "Green"
} else {
    Write-ColorOutput "⚠️ PostgreSQL client is not installed" "Yellow"
    Write-ColorOutput "📝 PostgreSQL client is recommended for connecting to RDS" "White"
    Write-ColorOutput "📥 Download from: https://www.postgresql.org/download/windows/" "White"
}

# Get public IP for security group configuration
Write-ColorOutput "\n🔍 Getting your public IP address..." "Yellow"
try {
    $publicIP = Invoke-RestMethod -Uri "https://api.ipify.org?format=text" -ErrorAction Stop
    Write-ColorOutput "✅ Your public IP: $publicIP" "Green"
    Write-ColorOutput "📝 Use this IP in terraform.tfvars for my_ip variable" "White"
} catch {
    Write-ColorOutput "⚠️ Could not determine your public IP" "Yellow"
    Write-ColorOutput "📝 Please manually check your IP at https://whatismyip.com" "White"
}

# Display next steps
Write-ColorOutput "\n🚀 Next Steps:" "Cyan"
Write-ColorOutput "1. Edit terraform.tfvars with your AWS credentials and configuration" "White"
Write-ColorOutput "2. Run: terraform init" "White"
Write-ColorOutput "3. Run: terraform plan" "White"
Write-ColorOutput "4. Run: terraform apply" "White"

# Offer to initialize Terraform
Write-ColorOutput "\n📋 Would you like to initialize Terraform now? (y/n)" "Cyan"
$initResponse = Read-Host
if ($initResponse -eq "y" -or $initResponse -eq "Y") {
    Write-ColorOutput "\n🔧 Initializing Terraform..." "Yellow"
    terraform init
}

# Final message
Write-ColorOutput "\n✅ Setup check completed!" "Green"
Write-ColorOutput "📚 Refer to README.md for detailed instructions" "White"
Write-ColorOutput "\n========================================\n" "Cyan"