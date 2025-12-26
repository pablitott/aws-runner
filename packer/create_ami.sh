#!/bin/bash
set -o pipefail  # Exit on undefined variables and pipe failures, but not on errors
# Script to create AWS EC2 AMI images using Packer
# Usage: ./create_ami.sh [ami-pattern] [region] [owner-id]
# Example: ./create_ami.sh aws_runner_terraform_v1.0.0 us-gov-east-1 812769740018
# Default values
AMI_NAME_PATTERN="${1:-gl_al2023_v1.0*}"
AWS_REGION="${2:-us-gov-east-1}"
OWNER_ID="${3:-812769740018}"

# verify if AMI already exists
source ./find_ami.sh "$AMI_NAME_PATTERN" "$AWS_REGION" "$OWNER_ID";
if [[ $? -eq 0 ]];  then
    echo "AMI '$AMI_NAME_PATTERN' already exists in region '$AWS_REGION' for owner '$OWNER_ID'. Exiting."
    echo "Use deregister_image.sh to remove old AMIs"
    return 1
fi
# ANSIBLE_SSH_ARGS="-oHostKeyAlgorithms=+ssh-rsa -oPubkeyAcceptedAlgorithms=+ssh-rsa" \
packer build -var "ami_name=$AMI_NAME_PATTERN" -var "aws_region=$AWS_REGION"  .