
# AMI Runner Terraform Infrastructure

This project provisions AWS infrastructure for an AMI runner using Terraform. Below is a description of each Terraform file in the `tf/` directory:

## File Descriptions

### `main.tf`
Defines the main AWS resources:
- **EC2 Instance**: Provisions the AMI runner instance.
- **Elastic IP**: Allocates and associates an Elastic IP to the instance.
- **DynamoDB Table**: Used for Terraform state locking.

### `provider.tf`
Configures the Terraform backend and AWS provider:
- **Backend**: Stores Terraform state in an S3 bucket and uses DynamoDB for state locking.
- **Provider**: Sets up AWS credentials, region, and default tags.

### `data.tf`
Declares data sources for AWS resources:
- **AMI Lookup**: Fetches the latest Amazon Linux 2023 AMI.
- **Availability Zones**: Lists available zones in the region.
- **S3 Bucket**: References the state bucket.

### `variables.tf`
Defines all input variables used throughout the configuration, including:
- Environment, region, instance type, AMI filters, networking, security, and tagging.

### `terraform.tfvars`
Provides concrete values for variables defined in `variables.tf`. Adjust these values for your environment.

### `ssh_key.tf`
Manages SSH key pairs:
- **TLS Private Key**: Generates a new SSH key pair.
- **AWS Key Pair**: Registers the public key with AWS.
- **Output**: Exposes the private key as a sensitive output.

### `vpc_data.tf`
Declares data sources for VPC and subnets:
- **Public Subnet**: Used for EC2 instance placement.
- (Commented) Examples for additional subnets and VPCs.

---

For more details, see the comments within each file. Adjust variable values and resource parameters as needed for your specific AWS environment.