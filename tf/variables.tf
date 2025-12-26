
###############################################################
# Terraform Variables for AMI Runner Infrastructure
#
# This file defines all input variables used throughout the
# Terraform configuration. Each variable is documented for clarity.
###############################################################

# Project name (used for tagging and resource naming)
variable "project_name" {
  type        = string
  # default     = "aws_runner"

  validation {
    condition     = length(var.project_name) > 0
    error_message = "Project name must not be empty."
  }
}

# gitlab_runner_environment name (used for tagging and resource naming)
variable "gitlab_runner_environment" {
  description = "gitlab_runner_environment tag value. Used for tagging and naming AWS resources (e.g., 'dev', 'prod')."
  type        = string
  # default     = "Testing"
  validation {
    condition     = length(var.gitlab_runner_environment) > 0
    error_message = "gitlab_runner_environment name must not be empty."
  }
}

# Name tag for the EC2 instance (used as a base for naming multiple instances)
variable "gitlab_runner_instance_name" {
  description = "Name tag for the EC2 instance. Used as a base name for all created instances."
  type        = string
  # default     = "al_micro_runner"
  validation {
    condition     = length(var.gitlab_runner_instance_name) > 0
    error_message = "EC2 name must not be empty."
  }
}

# EC2 instance type (e.g., t3.micro, t3.small)
variable "gitlab_runner_instance_type" {
  description = "EC2 instance type (e.g., t3.micro, t3.small)"
  type        = string
  default     = "t3.micro"
}


# AWS CLI profile to use for authentication (must be configured in ~/.aws/credentials)
variable "aws_region" {
  description = "AWS region to deploy resources in (e.g., us-gov-east-1, us-gov-west-1)"
  type        = string
  default     = "us-gov-east-1"
}

# Default username for SSH access to the EC2 instance (depends on the AMI)
variable "ec2_instance_username" {
  description = "Username for the EC2 instance (depends on the AMI, e.g., 'ec2-user' for Amazon Linux)"
  type        = string
  default     = "ec2-user"
}


# Path to the generated Ansible hosts file (used for configuration management)
variable "ansible_hosts_file" {
  description = "Path to the Ansible hosts file generated from Terraform outputs."
  type        = string
  default     = "./ansible_hosts.yaml"
}

variable "ssh_config_file" {
  description = "Path to the SSH config file generated from Terraform outputs."
  type        = string
  default     = "../ssh/config"
}

variable "gitlab_runner_token" {
  description = "GitLab token for accessing private repositories or CI/CD pipelines."
  type        = list(string)
  default     = []
}

variable "gitlab_runner_name" {
  description = "GitLab runner name for the CI/CD pipeline."
  type        = string
  default     = "aws_runner"
}

variable "gitlab_runner_url" {
  description = "GitLab instance URL."
  type        = string
  default     = "https://gitlab.sgssnrl.network"
}

# Path to the Ansible hosts template file (used for dynamic inventory generation)
variable "ansible_hosts_template" {
  description = "Path to the Ansible hosts template file for dynamic inventory generation."
  type        = string
  default     = "./templates/ansible_hosts.tftpl"
}

variable "ssh_config_template" {
  description = "Path to the SSH config template file for dynamic inventory generation."
  type        = string
  default     = "./templates/ssh_config.tftpl"
}

# Name filter for selecting the AMI (used in data source to find the correct AMI)
variable "gitlab_runer_ami_source" {
  description = "Name filter for selecting the AMI (e.g., 'Amazon Linux 2023*'). Used in the AMI data source."
  type        = string
  default     = "al2023-ami-2023*"
}


# EBS volume size in GB (root volume size for each EC2 instance)
variable "volume_size" {
  description = "Size of the EBS volume in GB (root volume size for each EC2 instance)"
  type        = number
  default     = 30
}


# EBS volume type (e.g., gp3, gp2, io1)
variable "volume_type" {
  description = "Type of the EBS volume (e.g., gp3, gp2, io1)"
  type        = string
  default     = "gp3"
}

# EBS volume IOPS (only for certain volume types, e.g., gp3, io1)
variable "volume_iops" {
  description = "IOPS for the EBS volume (only for certain volume types, e.g., gp3, io1)"
  type        = number
  default     = 3000
}


# EBS volume throughput (only for certain volume types, e.g., gp3)
variable "volume_throughput" {
  description = "Throughput for the EBS volume (only for certain volume types, e.g., gp3)"
  type        = number
  default     = 125
}

# Whether to delete the EBS volume on instance termination (true recommended for ephemeral workloads)
variable "delete_volume_on_termination" {
  description = "Whether to delete the EBS volume on instance termination (true recommended for ephemeral workloads)"
  type        = bool
  default     = true
}


# SSH key pair name for EC2 access (must exist in AWS or be created by Terraform)
variable "ssh_key_name" {
  description = "Key pair name for SSH access (must exist in AWS or be created by Terraform)"
  type        = string
  default     = "aws_runner"
}


# Private SSH key file name (where the generated private key will be saved)
variable "ssh_private_key_file_name" {
  description = "Private SSH key file name (where the generated private key will be saved)"
  type        = string
  default     = "aws_runner.pem"
}


# Subnet ID for EC2 instance placement (must exist in your VPC)
variable "subnet_id" {
  description = "Subnet ID where the instance will be launched (must exist in your VPC)"
  type        = string
  default     = "subnet-035fe5e7a11b92293"
}



# S3 bucket name for Terraform state
# TODO: Uncomment if using DynamoDB for state locking
variable "bucket_name" {
  description = "S3 bucket name for Terraform state"
  type        = string
  default     = "sgssdev-terraform-state"
}

# Terraform state backend configuration variables
# TODO: Uncomment if using DynamoDB for state locking
variable "terraform_state_bucket_name" {
  description = "S3 bucket name for Terraform state"
  type        = string
  default     = "ami_runner-terraform-state"
}

# TODO: Uncomment if using DynamoDB for state locking
variable "terraform_state_dynamodb_table" {
  description = "DynamoDB table name for Terraform state locking"
  type        = string
  default     = "ami_runner-tfstatelock"
}


# Common tags to apply to all resources (for cost allocation, management, and search)
variable "common_tags" {
  description = "Tags to apply to resources (for cost allocation, management, and search)"
  type        = map(string)
  default     = {
    Environment = "Testing"
    Project     = "aws_runner"
    Responsible = "Pablo Trujllo"
  }
}


# Elastic IP configuration variables (used if you want to associate static EIPs)
variable "eip_id" {
  description = "Elastic IP allocation ID (used if you want to associate static EIPs)"
  type        = string
  default     = "eipalloc-07bc3e7ffdcc51c1a"
}
variable "eip_ip" {
  description = "Elastic IP address (used if you want to associate static EIPs)"
  type        = string
  default     = "203.0.113.0"
}
variable "eip_name" {
  description = "Name tag for the Elastic IP (used if you want to associate static EIPs)"
  type        = string
  default     = "ami_runner_eip"
}

# AMI ID to use for the EC2 instance
# variable "ami_id" {
#   description = "AMI ID to use for the EC2 instance"
#   type        = string
#   default     = "ami-0adb133a899a3d561" # Replace with a valid AMI ID for your region and desired OS
# }
