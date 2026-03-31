# -------------------------------------------------------
# 01-multi-provider-module/modules/multi-region-app/main.tf
# Day 15 of the 30-Day Terraform Challenge
#
# KEY RULE: No provider blocks inside this module.
# Providers are always passed in by the caller.
#
# WHY: If this module defined its own provider "aws" {},
# it would create a separate unaliased provider completely
# disconnected from the root module's aliased providers.
# The module would have no way to know which region it
# should deploy to — that decision belongs to the caller.
#
# configuration_aliases tells Terraform which provider
# aliases this module expects to RECEIVE from its caller.
# Without this declaration, Terraform would not know
# that aws.primary and aws.replica are intentional
# aliases that must be wired in from outside.
# -------------------------------------------------------

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"

      # configuration_aliases declares which aliased
      # provider instances this module expects to receive.
      # The caller MUST pass both of these in via the
      # providers = {} map in the module call.
      configuration_aliases = [aws.primary, aws.replica]
    }
  }
}

# -------------------------------------------------------
# Primary S3 Bucket — deployed in the primary region
# The caller controls which region "primary" maps to
# -------------------------------------------------------
resource "aws_s3_bucket" "primary" {
  provider = aws.primary
  bucket   = "${var.app_name}-primary-${var.environment}"

  tags = {
    Name        = "${var.app_name}-primary"
    Environment = var.environment
    Region      = "primary"
    Project     = var.project_name
    Owner       = var.owner
  }
}

resource "aws_s3_bucket_versioning" "primary" {
  provider = aws.primary
  bucket   = aws_s3_bucket.primary.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "primary" {
  provider = aws.primary
  bucket   = aws_s3_bucket.primary.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# -------------------------------------------------------
# Replica S3 Bucket — deployed in the replica region
# Same configuration as primary, different provider
# -------------------------------------------------------
resource "aws_s3_bucket" "replica" {
  provider = aws.replica
  bucket   = "${var.app_name}-replica-${var.environment}"

  tags = {
    Name        = "${var.app_name}-replica"
    Environment = var.environment
    Region      = "replica"
    Project     = var.project_name
    Owner       = var.owner
  }
}

resource "aws_s3_bucket_versioning" "replica" {
  provider = aws.replica
  bucket   = aws_s3_bucket.replica.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "replica" {
  provider = aws.replica
  bucket   = aws_s3_bucket.replica.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
