# Automated AMI Generation Task

## Introduction
Amazon Machine Images (AMIs) are the foundational templates used to launch EC2 instances that run our builds workloads in AWS. By standardizing on AMIs, we ensure that every instance starts from a secure, consistent, and pre-configured baseline. Our automation supports both Amazon Linux 2023 (AL2023) and Red Hat Enterprise Linux 9 (RHEL9).

## Project Goals
- **Automate AMI Builds:** Maintain up-to-date, hardened AMIs for rapid and reliable EC2 deployments.
- **Consistency:** Ensure all deployed services use standardized, pre-approved images to reduce configuration drift and manual errors.
- **Security:** Apply required hardening and security best practices to every AMI build.
- **Efficiency:** Minimize repeated work (DRY principle) for team members by providing ready-to-use, pre-configured images.

## Workflow Overview
1. **Infrastructure as Code:** Use Terraform to provision AWS resources required for AMI building and deployment.
2. **Configuration Management:** Use Ansible to install and configure required packages and security settings on instances.
3. **CI/CD Automation:** Integrate with GitLab CI/CD to trigger AMI builds, tests, and deployments automatically.

## Benefits
- Faster, more reliable deployments
- Improved security posture
- Reduced manual intervention
- Easier compliance and auditing


## Infraestruture as Code
Using Terraform we can create all tghe resouces needed based on existing infraestructure

- aws region: us-gov-east
- vpc: 
    - rdt-dev - id: vpc-0cce60172f0dff3e9
- subnets
    - rdt-dev-public-1a: subnet-035fe5e7a11b92293
    - rdt-dev-private-1a: subnet-0dd92fa81cf392cd2 
    - rdt-dev-private-1b: subnet-044a6da8969827a65
    - rdt-dev-private-1c: subnet-09dda3ddba961158d
- S3 bucket: sgssdev-terraform-state
    - key: development/ami_runner/terraform.tfstate
- IAM Policies: (Temporaly full access while determine proper access level)
    - AmazonDynamoDBFullAccess
    - AmazonEC2FullAccess
    - AmazonS3FullAccess

## Basic Infraestructire to create
- IAM user
    - Group: gitlab_iam_group
        - Policies attached:
            - AmazonDynamoDBFullAccess
            - AmazonEC2FullAccess
            - AmazonS3FullAccess
    - AWS Credentials with access only to CLI
- aws_dynamodb_table
- S3 bucket: (to save terraform state)
    - sgssdev-terraform-state/development/ami_runner/terraform.tfstate
- EC2 Instance: (aws-runner-master)
    - Master gitlab runner to install gitlab-runner executor
- aws_security_group
    - access to port 22  ( no necessary for autoscaling group instances)
    - access to port 443 (no necessary for master EC2 )
- aws_ami: aws_runner_terraform
- aws_autoscaling_group
- aws_launch_template

---
## gitlab-runner configuration
Gitlab runner uses many kind of executors to accomplish the build process as:
    - Shell
    - SSH
    - Docker
    - instance
    - etc.

For this project we will use the __instance__ executor using the plugin __aws__ see [gitlab executors instance](https://docs.gitlab.com/runner/executors/instance/)
actually the configuration to be tested is as follows, this configuration is not the last since need to include security

```ini
[[runners]]
  name = "aws_runner-0"
  url = "https://gitlab.sgssnrl.network"
  token = "glrt-t3_uUjDSHkXDMNVZa7use6J"
  id = 215
  shell = "sh"
  tags = "aws-runner"
  executor = "instance"

[runners.autoscaler]
  plugin = "aws"
  capacity_per_instance = 1
  max_use_count = 1
  max_instances = 4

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


    