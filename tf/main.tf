

###############################################################
# Main Terraform Resources for AMI Runner Infrastructure
#
# This file provisions the EC2 instance, Elastic IP, and DynamoDB
# table for state locking. Each resource is documented for clarity.
###############################################################

# EC2 instance for running AMI builds
resource "aws_instance" "ami_runner" {
  count         = length(var.gitlab_runner_token)  # Create an instance for each GitLab token
  ami           = data.aws_ami.aws_ami_base.id  # AMI ID for the instance (see data.tf)
  instance_type = var.gitlab_runner_instance_type             # Instance type (e.g., t3.micro)
  key_name      = aws_key_pair.aws_gitlab_key_pair.key_name              # SSH key pair name
  subnet_id     = data.aws_subnet.public_0.id   # Subnet for the instance
  associate_public_ip_address = true            # Assign a public IP
  vpc_security_group_ids      = [aws_security_group.aws_runner_sg.id]  # Security groups
  iam_instance_profile       = aws_iam_instance_profile.gitlab-runner-master-profile.name

  
  root_block_device {
    delete_on_termination = var.delete_volume_on_termination # Delete volume on termination
    volume_size           = var.volume_size            # Root volume size in GB
    volume_type           = var.volume_type            # Volume type (General Purpose SSD)
    throughput            = var.volume_throughput      # EBS throughput (for gp3)
    iops                  = var.volume_iops            # IOPS (for io1/io2 volumes)
  }

  tags = {
    Name = "${var.gitlab_runner_instance_name}-${count.index}"
    gitlab_runner_name = "${var.gitlab_runner_name}-${count.index}" != null ? "${var.gitlab_runner_name}-${count.index}" : "no-name"
    Token = var.gitlab_runner_token[count.index] != null ? var.gitlab_runner_token[count.index] : "no-token"
  }
}

# Elastic IP for the EC2 instance
resource "aws_eip" "ami_runner_eip" {
  count = length(var.gitlab_runner_token)  # Create an EIP for each instance
  tags = {
    Name = "ami_runner_eip"
  }
}

# Associate the Elastic IP with the EC2 instance
resource "aws_eip_association" "ami_runner_eip_assoc" {
  count         = length(var.gitlab_runner_token)
  instance_id   = aws_instance.ami_runner[count.index].id
  allocation_id = aws_eip.ami_runner_eip[count.index].id
}

# DynamoDB table for Terraform state locking
resource "aws_dynamodb_table" "terraform_state_lock" {
  name         = var.terraform_state_dynamodb_table
  hash_key     = "LockID"    # Partition Key for state locking
  billing_mode = "PAY_PER_REQUEST"

 lifecycle {
   prevent_destroy = true
 }

  attribute {
    name = "LockID"
    type = "S"
  }
}

resource "local_file" "private_key" {
    content  = tls_private_key.ami_runner_ssh_key.private_key_pem
    filename = "../ssh/${var.ssh_private_key_file_name}"
    file_permission = "0600"
}


resource "aws_security_group" "aws_runner_sg" {
  name        = "aws-runner-sg"
  description = "Allow HTTPS and SSH traffic"
  vpc_id      = data.aws_vpc.selected.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow SSH from anywhere (for demonstration, restrict in production)
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow HTTPS from anywhere
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Allow all outbound traffic
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name = "aws-runner-sg"
  }
}