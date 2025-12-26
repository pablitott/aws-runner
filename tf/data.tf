
###############################################################
# Data Sources for AWS Resources
#
# These data sources fetch information about AMIs, availability zones,
# and S3 buckets required for the infrastructure.
###############################################################

# Fetch the most recent Amazon Linux 2023 AMI owned by the specified account
data "aws_ami" "aws_ami_base" {
    owners      = ["045324592363"]  # AWS account ID for AMI owner
    most_recent = true
    filter {
        name    = "name"
        values  = [var.gitlab_runer_ami_source]
    }
    filter {
        name   = "virtualization-type"
        values = ["hvm"]
    }
    filter {
        name   = "root-device-type"
        values = ["ebs"]
    }
    filter {
        name   = "architecture"
        values = ["x86_64"]
    }
    filter {
        name   = "state"
        values = ["available"]
    }
}

# List all available AWS availability zones in the region
data "aws_availability_zones" "available" {
    state = "available"
}

# Reference the S3 bucket for Terraform state
# TODO: Uncomment if using DynamoDB for state locking
data "aws_s3_bucket" "sgssdev-terraform-state" {
    bucket = var.bucket_name
}

# Reference the public subnet for EC2 instance placement
data "aws_subnet" "public_0" {
    id = "subnet-035fe5e7a11b92293"
}

# VPC ID for EC2 instance placement
data "aws_vpc" "selected" {
  id = "vpc-0cce60172f0dff3e9"
}