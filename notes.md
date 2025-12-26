# Develpment Notes 
## Install and initialize Gitlab-runner
Manually install gitlab-rumnner in the ec2-instance
```bash
curl -L "https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.rpm.sh" | sudo bash
sudo yum update
sudo yum install gitlab-runner
gitlab-runner register  --url https://gitlab.sgssnrl.network  --token glrt-t3_fg83z_EjPdR-ry-ysKgU --name ami_runner --executor shell
sudo systemctl start gitlab-runner
sudo systemctl enable gitlab-runner
sudo gitlab-runner run
```

## get temporal credentials for aws

```
role_arn=arn:aws-us-gov:iam::812769740018:role/RDT_Developer
session_name=aws-runner-session-$(date +%s)
source_profile=sgss-main

aws sts assume-role --role-arn $role_arn --role-session-name $session_name --profile $source_profile
```


### Solution
    - Apply the lifecycle to "aws_dynamodb_table" to prevent destroy 
    - to destroy execute terraform destroy -target aws_instance.ami_runner

    Command above will destroy the ec2-instances and the eip associated


      
Destroy 
terraform -chdir=tf plan -destroy -target aws_instance.ami_runner
terraform -chdir=tf apply -destroy -target aws_instance.ami_runner -auto-approve
## configuation for shell executor
```ini
concurrent = 1
check_interval = 0
shutdown_timeout = 0

[session_server]
  session_timeout = 1800

[[runners]]
  name = "aws_runner-0"
  url = "https://gitlab.sgssnrl.network"
  id = 215
  token = "glrt-t1_jnuis1otp8zmx3ubihjS"
  token_obtained_at = 2025-09-12T17:42:00Z
  token_expires_at = 0001-01-01T00:00:00Z
  executor = "shell"
  [runners.cache]
    MaxUploadedArchiveSize = 0
    [runners.cache.s3]
    [runners.cache.gcs]
    [runners.cache.azure]
```

[Last update use gitlab-runner instance exector](https://www.google.com/search?q=gitlab-runner+instance+executor+example&oq=gitlab-runner+instance+executor+example&gs_lcrp=EgZjaHJvbWUyBggAEEUYOdIBCDg2ODdqMGo3qAIIsAIB&sourceid=chrome&ie=UTF-8)

Backup of the current runner executor in gitlab_runner-0
```ini
concurrent = 10 # Maximum number of instances * capacity per instance

[[runners]]
  name = "instance autoscaler example"
  url = "https://gitlab.com"
  token = "<token>" # Replace with your runner registration token
  shell = "sh"
  executor = "instance"

  [runners.autoscaler]
    plugin = "aws" # Specifies the cloud provider plugin
    capacity_per_instance = 1 # Number of jobs an instance can handle concurrently
    max_use_count = 1 # Number of jobs an instance will process before being terminated
    max_instances = 10 # Maximum number of instances the autoscaler can provision

  [runners.autoscaler.plugin_config]
    # AWS-specific configuration for the plugin
    # Example: Region, instance type, AMI, etc.
    # These would be specific to your AWS setup
    # You might also use an IAM instance profile for credentials
    # instead of explicit credentials here.
    region = "us-east-1"
    instance_type = "t3.medium"
    ami_id = "ami-0abcdef1234567890" # Replace with your desired AMI ID
    # ... other AWS-specific configurations
```

### aws_runner_0 config.toml
[source](https://docs.gitlab.com/runner/configuration/advanced-configuration/#the-runnersinstance-section)
/etc/gitlab-runner/config.toml
sudo gitlab-runner fleeting install

aws_runner_master

```ini
# https://docs.gitlab.com/runner/configuration/advanced-configuration/#the-runnersinstance-section
# https://docs.gitlab.com/runner/configuration/advanced-configuration/#long-polling-issues

concurrent = 100
loglevel   = "warning"
log_format = "text"
check_interval = 3 # Value in seconds

[[runners]]
  name = "aws_runner-0"
  url = "https://gitlab.sgssnrl.network"
  token = "glrt-t1_jnuis1otp8zmx3ubihjS"    # gitlab-runner-0
#  token = "glrt-t3_uUjDSHkXDMNVZa7use6J"
  id = 215
  shell = "sh"
  tags = "aws-runner"
  executor = "instance"
  request_concurrency = 4
  limit = 10

[runners.autoscaler]
  plugin = "aws"
  capacity_per_instance = 10    # The number of jobs that can be executed concurrently by a single instance.
  max_use_count = 100           # The maximum number of times an instance can be used before it is scheduled for removal
  max_instances =3              # The maximum number of instances that are allowed, this is regardless of the instance state (pending, running, deleting).

#[[runners.autoscaler.policy]]
#  idle_count = 2
#  idle_time  = "24h"

 [runners.autoscaler.plugin_config] # plugin specific configuration (see plugin documentation)
    name             = "aws_gitlab_runner_autoscaling"                # AWS Autoscaling Group name
    profile          = "default"                     # optional, default is 'default'
    config_file      = "/home/ec2-user/.aws/config"      # optional, default is '~/.aws/config'
    credentials_file = "/home/ec2-user/.aws/credentials" # optional, default is '~/.aws/credentials'
    region           = "us-gov-east-1"
    instance_type    = "t3.micro"
    ami_id           = "ami-0209d523a6e962956" # Replace with your desired AMI ID



 [runners.autoscaler.connector_config]
    username          = "ec2-user"
    use_external_addr = true

  [[runners.autoscaler.policy]]
    idle_count = 5
    idle_time = "20m0s"
```


## Autoscaling groups
[autoScaling groups](https://docs.aws.amazon.com/autoscaling/ec2/userguide/create-your-first-auto-scaling-group.html)

AutoScaling group: aws_gitlab_runner_autoscaling
Launch Template: aws_gitlab_runner_tmpl

## Autoscaling IAM policy
[aws instance autoscaler iam recomended policy](https://gitlab.com/gitlab-org/fleeting/plugins/aws#recommended-iam-policy)
used in [autoscaler_policy.json](./tf/autoscaler_policy.json)
aws-gitlab-runner-policy

Data required:
  aws_region: us-gov-east-1
  aws account id: 812769740018
  autoscaling group name:


## IAM atach policy
Policy name: aws-gitlab-runner-iam-policy
Following policy does not allow to attach "aws-gitlab-runner-role" into the EC2 instance just created
Group gitlab_iam_group has the following oPolicies

AmazonDynamoDBFullAccess AWS managed
AmazonEC2FullAccess      AWS managed
AmazonS3FullAccess       AWS managed
AutoScalingFullAccess    AWS managed
aws-gitlab-runner-iam-policy  Customer managed  (to be improved)
IAMFullAccess             AWS Managed to be removed


```json
{
	"Version": "2012-10-17",
	"Statement": [
		{
			"Sid": "VisualEditor0",
			"Effect": "Allow",
			"Action": [
				"iam:UpdateAssumeRolePolicy",
				"iam:DeleteAccountPasswordPolicy",
				"iam:PutRolePermissionsBoundary",
				"iam:PutUserPermissionsBoundary",
				"iam:AttachUserPolicy",
				"iam:DeleteUserPolicy",
				"iam:DeletePolicy",
				"iam:AttachRolePolicy",
				"iam:DeleteUserPermissionsBoundary",
				"iam:PutRolePolicy",
				"iam:DeleteRolePermissionsBoundary",
				"iam:CreatePolicy",
				"iam:DetachRolePolicy",
				"iam:AttachGroupPolicy",
				"iam:DeleteRolePolicy",
				"iam:PutUserPolicy",
				"iam:DetachGroupPolicy",
				"iam:CreatePolicyVersion",
				"iam:DeleteGroupPolicy",
				"iam:DetachUserPolicy",
				"iam:DeletePolicyVersion",
				"iam:PutGroupPolicy",
				"iam:SetDefaultPolicyVersion"
			],
			"Resource": "*"
		}
	]
}
`
```
[Setup Gitlab Runner in AWS Ec2](https://sunilhari.medium.com/setup-gitlab-runner-in-aws-ec2-7f980d3bdfa1)

## Manage AMI updates for AWS Auto Scaling groups with AWS Lambda and AWS Systems Manager
[source](https://aws.amazon.com/blogs/mt/manage-ami-updates-for-aws-auto-scaling-groups-with-aws-lambda-and-aws-systems-manager/)

 