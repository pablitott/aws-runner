#!/bin/bash

# Script to find AWS EC2 AMI images and return error when not found
# Usage: ./find_ami.sh [ami-name-pattern] [region] [owner-id]

# set -euo pipefail  # Exit on error, undefined variables, and pipe failures

# echo "Searching for AMI with pattern: $AMI_NAME_PATTERN"
# echo "Region: $AWS_REGION"
# echo "Owner: $OWNER_ID"
# Default values
AMI_NAME_PATTERN="${1:-aws_runner_terraform*}"
AWS_REGION="${2:-us-gov-east-1}"
OWNER_ID="${3:-812769740018}"

echo "Searching for AMI with pattern: $AMI_NAME_PATTERN"
echo "Region: $AWS_REGION"
echo "Owner: $OWNER_ID"

# Find AMI using AWS CLI
AMI_RESULT=$(aws ec2 describe-images \
    --region "$AWS_REGION" \
    --owners "$OWNER_ID" \
    --filters "Name=name,Values=$AMI_NAME_PATTERN" \
              "Name=state,Values=available" \
    --query 'Images[0].ImageId' \
    --output text 2>/dev/null || echo "None")

# Check if AMI was found
if [ "$AMI_RESULT" = "None" ] || [ "$AMI_RESULT" = "null" ] || [ -z "$AMI_RESULT" ]; then
    echo "ERROR: No AMI found matching pattern '$AMI_NAME_PATTERN' in region '$AWS_REGION' for owner '$OWNER_ID'"
    echo "Available AMIs for this owner:"
    aws ec2 describe-images \
        --region "$AWS_REGION" \
        --owners "$OWNER_ID" \
        --query 'Images[*].[ImageId,Name,CreationDate]' \
        --output table || echo "Failed to list available AMIs"
    return 1
else
    echo "SUCCESS: Found AMI: $AMI_RESULT"
    # Get additional details
    aws ec2 describe-images \
        --region "$AWS_REGION" \
        --image-ids "$AMI_RESULT" \
        --query 'Images[0].[ImageId,Name,Description,CreationDate,Architecture]' \
        --output table
    return 0
fi