terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Reads who you are, so the bucket name can include your account ID
data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "tfstate" {

  #checkov:skip=CKV2_AWS_62:No consumer for bucket event notifications
  #checkov:skip=CKV_AWS_144:Cross-region replication adds cost. Versioning already protects against overwrites and deletes.
  #checkov:skip=CKV_AWS_145:State is encrypted with SSE-S3 (AES256). A KMS key adds monthly cost for a single-account learning project.
  #checkov:skip=CKV_AWS_18:Access logging needs a second bucket. Accepted for a single-owner state bucket.
  bucket = "tfstate-${data.aws_caller_identity.current.account_id}-us-east-1"

  lifecycle {
    prevent_destroy = true # Terraform refuses to delete this bucket
  }

  tags = {
    Project   = "platform-eks-gitops"
    ManagedBy = "terraform"
    Purpose   = "terraform-state"
  }
}

# Keeps old versions of the state file, so a bad write can be undone
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypts the state file at rest
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Makes it impossible to make the bucket public by mistake
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "state_bucket" {
  value = aws_s3_bucket.tfstate.bucket
}

resource "aws_s3_bucket_lifecycle_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    id     = "expire-old-state-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 90
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

