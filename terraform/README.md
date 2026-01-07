# Terraform S3 Bucket Configuration

This Terraform configuration creates a secure S3 bucket in AWS account `331038362801` with security best practices.

## Prerequisites

1. **AWS CLI**: Install and configure AWS CLI
   ```bash
   brew install awscli  # macOS
   ```

2. **Terraform**: Install Terraform (version >= 1.0)
   ```bash
   brew install terraform  # macOS
   ```

3. **AWS Credentials**: IAM user credentials for account `331038362801`

## Features

- ✅ S3 bucket with customizable name
- ✅ Server-side encryption (AES256 or KMS)
- ✅ Versioning support
- ✅ Public access blocking (all public access denied)
- ✅ Account validation to prevent deployment to wrong account
- ✅ Automatic tagging with project metadata

## Quick Start

### Step 1: Configure AWS Profile

Create a named profile for this AWS account to avoid interfering with other AWS credentials:

```bash
aws configure --profile terraform-331038362801
```

Enter when prompted:
- **AWS Access Key ID**: [your terraform-user access key]
- **AWS Secret Access Key**: [your terraform-user secret key]
- **Default region name**: `us-east-1`
- **Default output format**: `json`

### Step 2: Verify Account

Confirm you're using the correct AWS account:

```bash
aws sts get-caller-identity --profile terraform-331038362801
```

Expected output:
```json
{
    "Account": "331038362801",
    "Arn": "arn:aws:iam::331038362801:user/terraform-user"
}
```

### Step 3: Review Configuration

Edit `terraform.tfvars` if needed (already configured):

```hcl
bucket_name = "data-analytics-331038362801-dev"  # Must be globally unique
aws_region  = "us-east-1"
environment = "dev"
```

### Step 4: Initialize Terraform

```bash
cd terraform
terraform init
```

### Step 5: Preview Changes

```bash
terraform plan
```

### Step 6: Create the S3 Bucket

```bash
terraform apply
```

Type `yes` when prompted, or use `-auto-approve` flag:

```bash
terraform apply -auto-approve
```

### Step 7: View Outputs

```bash
terraform output
```

## Configuration Variables

### Required Variables

- `bucket_name`: Globally unique S3 bucket name (must be unique across all AWS accounts)

### Optional Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `aws_region` | AWS region | `us-east-1` |
| `project_name` | Project name for tagging | `data-analytics` |
| `environment` | Environment name (dev/staging/prod) | `dev` |
| `enable_versioning` | Enable bucket versioning | `true` |
| `sse_algorithm` | Encryption algorithm (AES256 or aws:kms) | `AES256` |
| `kms_master_key_id` | KMS key ID (if using aws:kms) | `null` |
| `block_public_access` | Block all public access | `true` |
| `bucket_description` | Bucket description | `S3 bucket for data and analytics` |

## Security Features

### 🔒 Encryption
All data is encrypted at rest using either:
- **AES256**: AWS-managed encryption keys (default, recommended)
- **KMS**: Customer-managed encryption keys (set `sse_algorithm = "aws:kms"`)

### 🔒 Public Access
By default, all public access is blocked:
- Block public ACLs: ✅
- Block public policies: ✅
- Ignore public ACLs: ✅
- Restrict public buckets: ✅

### 🔒 Versioning
Bucket versioning is enabled by default to protect against accidental deletion and provide audit trail.

### 🔒 Account Validation
The provider configuration validates that you're deploying to account `331038362801` to prevent accidental deployment to wrong account.

## File Structure

```
terraform/
├── provider.tf          # AWS provider configuration
├── main.tf             # S3 bucket resources
├── variables.tf        # Variable definitions
├── outputs.tf          # Output values
├── terraform.tfvars    # Variable values (do not commit to git)
├── .gitignore          # Git ignore rules
└── README.md           # This file
```

## AWS Resources Created

When you run `terraform apply`, the following resources are created:

1. **aws_s3_bucket.main** - The S3 bucket
2. **aws_s3_bucket_versioning.main** - Versioning configuration
3. **aws_s3_bucket_server_side_encryption_configuration.main** - Encryption settings
4. **aws_s3_bucket_public_access_block.main** - Public access block settings

## Usage Examples

### Upload a File

```bash
aws s3 cp myfile.txt s3://data-analytics-331038362801-dev/ \
  --profile terraform-331038362801
```

### List Bucket Contents

```bash
aws s3 ls s3://data-analytics-331038362801-dev/ \
  --profile terraform-331038362801
```

### Sync a Directory

```bash
aws s3 sync ./local-folder s3://data-analytics-331038362801-dev/folder/ \
  --profile terraform-331038362801
```

### Download a File

```bash
aws s3 cp s3://data-analytics-331038362801-dev/myfile.txt ./local-file.txt \
  --profile terraform-331038362801
```

### Using Different Encryption

To use KMS encryption instead of AES256, update `terraform.tfvars`:

```hcl
sse_algorithm     = "aws:kms"
kms_master_key_id = "arn:aws:kms:us-east-1:331038362801:key/YOUR-KEY-ID"
```

Then apply the changes:

```bash
terraform apply
```

## Managing Multiple Environments

To create buckets for different environments (dev, staging, prod):

### Option 1: Use Workspaces

```bash
# Create dev workspace
terraform workspace new dev
terraform apply -var="environment=dev" -var="bucket_name=data-analytics-331038362801-dev"

# Create prod workspace
terraform workspace new prod
terraform apply -var="environment=prod" -var="bucket_name=data-analytics-331038362801-prod"

# Switch between workspaces
terraform workspace select dev
```

### Option 2: Use Separate Directories

```bash
# Create separate directories
mkdir -p environments/dev environments/prod

# Copy configuration to each
cp *.tf environments/dev/
cp *.tf environments/prod/

# Edit terraform.tfvars in each directory with environment-specific values
```

## Terraform State

The Terraform state file (`terraform.tfstate`) contains sensitive information about your infrastructure.

**Important:**
- ⚠️ Do NOT commit `terraform.tfstate` to version control
- 🔒 Store it securely (consider using remote state with S3 + DynamoDB)
- 🔄 Share state with team members using remote backend

### Setting Up Remote State (Recommended)

Create a `backend.tf` file:

```hcl
terraform {
  backend "s3" {
    bucket         = "terraform-state-331038362801"
    key            = "data-analytics/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
    profile        = "terraform-331038362801"
  }
}
```

## Cleanup

To destroy the S3 bucket and all associated resources:

```bash
terraform destroy
```

Type `yes` when prompted.

⚠️ **Warning**: 
- This will permanently delete the S3 bucket
- If the bucket contains objects, you must delete them first or set `force_destroy = true` in the bucket resource
- Make sure to backup any important data before destroying

## Troubleshooting

### Issue: Bucket Name Already Exists

```
Error: creating Amazon S3 Bucket: BucketAlreadyExists
```

**Solution**: S3 bucket names must be globally unique. Choose a different name by updating `bucket_name` in `terraform.tfvars`.

### Issue: Access Denied

```
Error: AccessDenied: User is not authorized to perform: s3:CreateBucket
```

**Solution**: Ensure your IAM user (`terraform-user`) has the necessary permissions. Required permissions:
- `s3:CreateBucket`
- `s3:DeleteBucket`
- `s3:PutBucketVersioning`
- `s3:PutEncryptionConfiguration`
- `s3:PutBucketPublicAccessBlock`
- `s3:GetBucket*`
- `s3:ListBucket`

### Issue: Wrong Account

```
Error: AWS account ID 123456789012 not in list of allowed IDs
```

**Solution**: Verify you're using credentials for account `331038362801`:

```bash
aws sts get-caller-identity --profile terraform-331038362801
```

### Issue: Region Mismatch

```
Error: The authorization header is malformed; the region 'us-east-1' is wrong; expecting 'eu-west-1'
```

**Solution**: The bucket name is already taken by someone else in a different region. Choose a different, globally unique bucket name.

## IAM Policy for Terraform User

Minimum IAM policy required for `terraform-user`:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:CreateBucket",
        "s3:DeleteBucket",
        "s3:PutBucketVersioning",
        "s3:GetBucketVersioning",
        "s3:PutEncryptionConfiguration",
        "s3:GetEncryptionConfiguration",
        "s3:PutBucketPublicAccessBlock",
        "s3:GetBucketPublicAccessBlock",
        "s3:PutBucketTagging",
        "s3:GetBucketTagging",
        "s3:ListBucket",
        "s3:GetBucketLocation"
      ],
      "Resource": [
        "arn:aws:s3:::data-analytics-*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:ListAllMyBuckets"
      ],
      "Resource": "*"
    }
  ]
}
```

## Best Practices

1. ✅ **Use Named Profiles**: Keep credentials separate using AWS profiles
2. ✅ **Enable Versioning**: Protects against accidental deletion
3. ✅ **Enable Encryption**: Always encrypt data at rest
4. ✅ **Block Public Access**: Keep buckets private by default
5. ✅ **Use Unique Names**: Include account ID and environment in bucket names
6. ✅ **Tag Resources**: Use consistent tagging for cost tracking and organization
7. ✅ **Review Plans**: Always run `terraform plan` before `apply`
8. ✅ **Remote State**: Use S3 backend for team collaboration

## Current Deployment

**Created**: January 7, 2026  
**Bucket Name**: `data-analytics-331038362801-dev`  
**Region**: `us-east-1`  
**Account**: `331038362801`  
**ARN**: `arn:aws:s3:::data-analytics-331038362801-dev`

## Resources

- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS S3 Documentation](https://docs.aws.amazon.com/s3/)
- [S3 Security Best Practices](https://docs.aws.amazon.com/AmazonS3/latest/userguide/security-best-practices.html)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)

## Support

For issues or questions:
1. Check the Troubleshooting section above
2. Review Terraform plan output carefully
3. Verify AWS credentials and permissions
4. Check AWS CloudTrail for detailed error messages
