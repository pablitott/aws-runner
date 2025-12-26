
###############################################################
# Terraform Backend and AWS Provider Configuration
#
# This file configures the backend for remote state storage and
# sets up the AWS provider with required credentials and tags.
###############################################################
# Configure the AWS provider with credentials and default tags
    # make sure the default aws credentials and config files are set properly
    # In case the aws credentials and config files are not in the default location, specify them here
    # define the environment variables 
    #   AWS_SHARED_CREDENTIALS_FILE and AWS_CONFIG_FILE with the proper location of the files, e.g.
    # shared_config_files    = ["../aws/config"]
    # shared_credentials_files = ["../aws/credentials"]
###############################################################

terraform {

    # S3 backend for storing Terraform state
    backend "s3" {
        bucket         = "sgssdev-terraform-state"  # S3 bucket for state
        key            = "development/ami_runner/terraform.tfstate"  # State file path
        # TODO: Uncomment if using DynamoDB for state locking
        dynamodb_table = "ami_runner-tfstatelock"  # DynamoDB table for state locking
        encrypt        = true
        # use_lockfile = true
    }

    required_providers {
        aws = {
            source  = "hashicorp/aws"
            version = ">= 4.0"
        }
    }
}

# Configure the AWS provider with credentials and default tags
provider "aws" {
    default_tags {
        tags = var.common_tags
    }
    
}

# Get the current AWS partition (e.g., aws, aws-cn, aws-us-gov)
data "aws_partition" "current" {}
# Get the current AWS caller identity (account ID, ARN, user ID)
data "aws_caller_identity" "current" {}
# Get the current AWS region
data "aws_region" "current" {}  

output "aws_partition" {
  value = data.aws_partition.current.partition
}
output "aws_user_arn" {
  value = data.aws_caller_identity.current.arn
}
output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}
output "aws_region" {
  value = data.aws_region.current
}

