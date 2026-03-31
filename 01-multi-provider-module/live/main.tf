# -------------------------------------------------------
# 01-multi-provider-module/live/main.tf
# Day 15 of the 30-Day Terraform Challenge
#
# This is the ROOT MODULE — it defines the provider
# instances and passes them into the child module.
#
# The providers = {} map is how you wire root providers
# into modules that use configuration_aliases.
# Left side  = the alias the MODULE expects (aws.primary)
# Right side = the provider instance in THIS config (aws.primary)
# -------------------------------------------------------

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket       = "belinda-terraform-state-30daychallenge"
    key          = "day15/multi-provider/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}

# -------------------------------------------------------
# Primary provider — us-east-1
# -------------------------------------------------------
provider "aws" {
  alias  = "primary"
  region = "us-east-1"

  default_tags {
    tags = {
      ManagedBy = "Terraform"
      Day       = "Day 15"
    }
  }
}

# -------------------------------------------------------
# Replica provider — us-west-2
# -------------------------------------------------------
provider "aws" {
  alias  = "replica"
  region = "us-west-2"

  default_tags {
    tags = {
      ManagedBy = "Terraform"
      Day       = "Day 15"
    }
  }
}

# -------------------------------------------------------
# Module call — passes provider instances into the module
#
# providers = {} is the wiring map:
# "aws.primary" on the LEFT is the alias the MODULE declares
#               in its configuration_aliases
# "aws.primary" on the RIGHT is the provider alias we
#               defined above in this root config
# -------------------------------------------------------
module "multi_region_app" {
  source = "../modules/multi-region-app"

  app_name     = "belinda-day15"
  environment  = "dev"
  project_name = "30-Day Terraform Challenge"
  owner        = "Belinda Ntinyari"

  providers = {
    aws.primary = aws.primary
    aws.replica = aws.replica
  }
}
