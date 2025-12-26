###############################################################
# SSH Key Pair Management for EC2 Access
#
# This file creates a new SSH key pair using Terraform's TLS provider
# and registers the public key with AWS for use with EC2 instances.
# The private key is output as a sensitive value for secure retrieval.
###############################################################

# Register the generated public key with AWS as a key pair
resource "aws_key_pair" "aws_gitlab_key_pair" {
  key_name   = var.ssh_key_name  # Name for the key pair in AWS
  public_key = tls_private_key.ami_runner_ssh_key.public_key_openssh  # Public key generated below

 lifecycle {
   prevent_destroy = true
 }
  tags = {
    Name = var.ssh_key_name
    
  }
}

# Generate a new RSA private key (4096 bits) for SSH access
resource "tls_private_key" "ami_runner_ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Output the generated private key (PEM format)
# Marked as sensitive to avoid accidental exposure in logs or state files
output "private_key" {
  value     = tls_private_key.ami_runner_ssh_key.private_key_pem
  sensitive = true
}