# packer script to create an AWS AMI with Ansible provisioning
# Usage: packer build aws-runner-local.pkr.hcl
# Reference: https://www.packer.io/docs/language/hcl/configuration
# this script copy the ansibele playbook to the instance and runs it locally

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "aws_region" {
  type        = string
  description = "The AWS region to build the AMI in."
  default     = "us-gov-east-1" # us-gov-east-1, us-gov-west-1
}

variable "ami_name" {
  type    = string
  default = "aws-runner-image"
}

variable "source_ami" {
  type        = string
  description = "The base AMI ID to use for building the custom AMI."
  default     = "ami-007639c83175f0580"
  # "ami-0b6a3ef371454b8a4"
}

variable "ssh_username" {
  type    = string
  default = "ec2-user"
}

variable "ssh_keypair_name" {
  type    = string
  default = "aws_runner"
}

variable "aws_vpc_id" {
  type    = string
  default = "vpc-0cce60172f0dff3e9" 
}

variable "aws_subnet_selected" {
  type    = string
  default = "subnet-035fe5e7a11b92293"
}

variable "ami_name_filter" {
  description = "Name filter for selecting the AMI (e.g., 'Amazon Linux 2023*'). Used in the AMI data source."
  type        = string
  default     = "al2023-ami-2023*"
}

variable "skip_create_ami"{
  type    = bool
  default = false
  }

variable "ami_owner_id" {
  description = "The AWS account ID that owns the AMI. Used in the AMI data source."
  type        = string
  default     = "045324592363" # Amazon
}
variable "force_deregister" {
  type    = bool
  default = true
}
variable "force_delete_snapshot" {
  type    = bool
  default = true
}
packer {
  required_plugins {
    amazon = {
    source  = "github.com/hashicorp/amazon"
    version = "~> 1.2.8"
    }
  }
  required_plugins {
    ansible = {
      version = "~> 1"
      source  = "github.com/hashicorp/ansible"
    }
  }

}

source "amazon-ebs" "aws_runner" {
  ami_name           = var.ami_name
  ami_description    = "AMI for GitLab Runner installed via Ansible"
  force_deregister   = var.force_deregister
  force_delete_snapshot = var.force_delete_snapshot

  # assume_role {
  #   role_arn      = "arn:aws-us-gov:iam::812769740018:role/gitlab-runner-master-role"
  #   session_name  = "PackerAssumeRoleSession"
  #   # external_id   = "OPTIONAL_EXTERNAL_ID"
  #   duration_seconds = 3600 // 1 hour
  # }

  instance_type      = var.instance_type
  region             = var.aws_region

  ssh_username       = var.ssh_username
  vpc_id             = var.aws_vpc_id
  subnet_id          = var.aws_subnet_selected
  associate_public_ip_address = true
  skip_create_ami    = var.skip_create_ami
  
  ami_block_device_mappings  {
      device_name = "/dev/xvda" // Or appropriate device name for your AMI (e.g., /dev/sda1) xvda for Amazon Linux 2
      volume_size = 40          // Specify the desired volume size in GiB
      delete_on_termination = true
    }
  

  source_ami_filter {
    filters = {
      root-device-type    = "ebs"
      virtualization-type = "hvm"
      architecture        = "x86_64"
      state               = "available"
    }
    owners      = [var.ami_owner_id]
    most_recent = true
  }

  tags = {
    Name        = var.ami_name
    Environment = "Testing"
    CreatedBy   = "Packer"
    Project     = "AWS GitLab Runner"
    Responsible  = "Pablo Trujillo Tapia"
  }

}

build {
  name = "aws_gitlab_runner_image"
  sources = ["source.amazon-ebs.aws_runner"]
  
  provisioner "shell" {
    # need time to finish initial updates
    pause_before = "10s"
    inline = [
      # make sure we can reach the internet
      "ping -c 3 google.com",
      # update the instance
      "sudo yum update -y",
      # install python3 and pip3 as a pre-requisite for ansible
      "sudo yum install -y python3-pip",
      # uncomment when using ansible-local, we need to install ansible on the instance
      # "pip3 install ansible"
    ]
  }

  provisioner "ansible" {
    user = var.ssh_username
    command = "ansible-playbook"
    playbook_file = "ansible-packer.yml"
    
    ansible_env_vars = [
      "ANSIBLE_SCP_EXTRA_ARGS=-O", # Use -O to avoid using scp for file transfers, without this ansible provisioner will fail
    ]
    extra_arguments = [
      "-e", "ansible_python_interpreter=/usr/bin/python3",
    ]
  }
}