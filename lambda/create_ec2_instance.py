import json
import boto3
import logging

# Configure logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    """
    AWS Lambda function to create an EC2 instance
    
    Expected event parameters:
    - ami_id: AMI ID to launch
    - instance_type: EC2 instance type (default: t3.micro)
    - key_name: SSH key pair name
    - subnet_id: Subnet ID for instance placement
    - security_group_ids: List of security group IDs
    - tag_name: Name tag for the instance
    """
    
    try:
        # Initialize EC2 client
        ec2 = boto3.client('ec2')
        
        # Extract parameters from event
        ami_id = event.get('ami_id')
        instance_type = event.get('instance_type', 't3.micro')
        key_name = event.get('key_name')
        subnet_id = event.get('subnet_id')
        security_group_ids = event.get('security_group_ids', [])
        tag_name = event.get('tag_name', 'Lambda-Created-Instance')
        
        # Validate required parameters
        if not ami_id:
            raise ValueError("ami_id is required")
        if not subnet_id:
            raise ValueError("subnet_id is required")
        
        # Prepare instance parameters
        instance_params = {
            'ImageId': ami_id,
            'MinCount': 1,
            'MaxCount': 1,
            'InstanceType': instance_type,
            'SubnetId': subnet_id,
            'TagSpecifications': [
                {
                    'ResourceType': 'instance',
                    'Tags': [
                        {
                            'Key': 'Name',
                            'Value': tag_name
                        },
                        {
                            'Key': 'CreatedBy',
                            'Value': 'Lambda'
                        }
                    ]
                }
            ]
        }
        
        # Add optional parameters if provided
        if key_name:
            instance_params['KeyName'] = key_name
            
        if security_group_ids:
            instance_params['SecurityGroupIds'] = security_group_ids
        
        # Create EC2 instance
        logger.info(f"Creating EC2 instance with AMI: {ami_id}")
        response = ec2.run_instances(**instance_params)
        
        # Extract instance information
        instance = response['Instances'][0]
        instance_id = instance['InstanceId']
        
        logger.info(f"Successfully created EC2 instance: {instance_id}")
        
        # Return success response
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'EC2 instance created successfully',
                'instance_id': instance_id,
                'ami_id': ami_id,
                'instance_type': instance_type,
                'subnet_id': subnet_id,
                'state': instance['State']['Name']
            })
        }
        
    except Exception as e:
        logger.error(f"Error creating EC2 instance: {str(e)}")
        
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': 'Failed to create EC2 instance',
                'message': str(e)
            })
        }