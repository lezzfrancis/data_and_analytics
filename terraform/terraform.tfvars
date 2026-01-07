# Copy this file to terraform.tfvars and update with your values
# cp terraform.tfvars.example terraform.tfvars

# AWS Configuration
aws_region   = "us-east-1"
project_name = "data-analytics"
environment  = "dev"

# S3 Bucket Configuration
bucket_name        = "data-analytics-331038362801-dev"  # Must be globally unique
bucket_description = "S3 bucket for data and analytics workloads"

# Security Settings
enable_versioning   = true
sse_algorithm       = "AES256"  # Use "aws:kms" for KMS encryption
block_public_access = true
