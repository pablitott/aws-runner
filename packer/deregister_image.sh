#!/bin/bash

# Script to deregister AWS EC2 AMI images created by packer/create_ami.sh
# Usage: ./deregister_image.sh [ami-name-pattern] [region] [owner-id]
# Example: ./deregister_image.sh aws-runner-image-* us-gov-east-1 812769740018

# set -euo pipefail  # Exit on error, undefined variables, and pipe failures

# Source the find_ami.sh script for AMI discovery
AMI_NAME_PATTERN="${1:-aws-runner-image*}"
AWS_REGION="${2:-us-gov-east-1}"
OWNER_ID="${3:-812769740018}"
source ./find_ami.sh "$AMI_NAME_PATTERN" "$AWS_REGION" "$OWNER_ID"

if [ $? -eq 0 ]; then
    echo "AMI '$AMI_NAME_PATTERN' found. Proceeding with deregistration."
else
    echo "No AMI found matching pattern '$AMI_NAME_PATTERN'. Exiting."
    return 1
fi

echo "Deregistering AMI with pattern: $AMI_NAME_PATTERN"
echo "Region: $AWS_REGION"
echo "Owner: $OWNER_ID"

# Find all AMIs matching the pattern
AMI_IDS=$(aws ec2 describe-images \
    --region "$AWS_REGION" \
    --owners "$OWNER_ID" \
    --filters "Name=name,Values=$AMI_NAME_PATTERN" \
              "Name=state,Values=available" \
    --query 'Images[*].ImageId' \
    --output text 2>/dev/null || echo "")

# Check if any AMIs were found
if [ -z "$AMI_IDS" ] || [ "$AMI_IDS" = "None" ]; then
    echo "ERROR: No AMIs found matching pattern '$AMI_NAME_PATTERN' in region '$AWS_REGION' for owner '$OWNER_ID'"
    return 1
fi

echo "Found AMIs to deregister: $AMI_IDS"

# Process each AMI
for AMI_ID in $AMI_IDS; do
    echo "Processing AMI: $AMI_ID"
    
    # Get snapshot IDs associated with the AMI
    SNAPSHOTS=$(aws ec2 describe-images \
        --region "$AWS_REGION" \
        --image-ids "$AMI_ID" \
        --query 'Images[0].BlockDeviceMappings[*].Ebs.SnapshotId' \
        --output text 2>/dev/null || echo "")
    
    # Deregister the AMI
    echo "Deregistering AMI: $AMI_ID"
    if aws ec2 deregister-image --region "$AWS_REGION" --image-id "$AMI_ID"; then
        echo "SUCCESS: AMI $AMI_ID deregistered"
        
        # Delete associated snapshots if they exist
        if [ -n "$SNAPSHOTS" ] && [ "$SNAPSHOTS" != "None" ]; then
            echo "Deleting associated snapshots: $SNAPSHOTS"
            for SNAP_ID in $SNAPSHOTS; do
                if [ "$SNAP_ID" != "None" ] && [ -n "$SNAP_ID" ]; then
                    echo "Deleting snapshot: $SNAP_ID"
                    if aws ec2 delete-snapshot --region "$AWS_REGION" --snapshot-id "$SNAP_ID"; then
                        echo "SUCCESS: Snapshot $SNAP_ID deleted"
                    else
                        echo "WARNING: Failed to delete snapshot $SNAP_ID"
                    fi
                fi
            done
        else
            echo "No snapshots found for AMI $AMI_ID"
        fi
    else
        echo "ERROR: Failed to deregister AMI $AMI_ID"
        return 1
    fi
    
    echo "---"
done

echo "AMI deregistration process completed"