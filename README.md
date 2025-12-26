
# AWS AMI Automation Runner

This project automates the creation and maintenance of Amazon Machine Images (AMIs) for EC2 workloads using GitLab CI/CD, Terraform, and Ansible. It helps ensure consistent, secure, and up-to-date base images for your AWS deployments.

---

## What is an AMI?
An **Amazon Machine Image (AMI)** is a pre-configured template for launching EC2 instances in AWS. AMIs provide the information required to launch an instance, including the operating system, application server, and applications.

---

## Project Goals
- **Automate** the build and update of AMIs for AL2023 and RHEL9.
- **Standardize** configurations and hardening across all EC2 instances.
- **Reduce manual work** and ensure up-to-date, secure images for all deployments.

---

## Workflow Overview
1. **Infrastructure as Code**: Use Terraform (see `tf/` directory) to provision AWS resources for the AMI runner.
2. **Configuration Management**: Use Ansible (see `ansible/` directory) to configure instances and apply hardening.
3. **CI/CD Automation**: Use GitLab CI/CD (`.gitlab-ci.yml`) to orchestrate AMI builds and updates automatically.

---

## Prerequisites
- AWS account with appropriate permissions
- GitLab repository with CI/CD enabled
- Terraform and Ansible installed locally (or in your CI environment)
- AWS CLI configured (`.aws/config` and `.aws/credentials`)

---

## Usage
1. **Clone this repository**
2. **Configure AWS credentials** in `.aws/` directory
3. **Customize variables** in `tf/terraform.tfvars` and Ansible playbooks as needed
4. **Provision infrastructure**:
	- `cd tf && terraform init && terraform apply`
5. **Run Ansible playbooks** to configure the AMI runner
6. **Trigger the GitLab pipeline** to build and publish new AMIs

---

## Related Files & Directories
- `tf/` – Terraform scripts for AWS infrastructure
- `ansible/` – Ansible playbooks and inventory
- `.aws/` – AWS CLI configuration and credentials
- `.gitlab-ci.yml` – GitLab CI/CD pipeline definition (add if missing)

---

## Notes
- Supports both Amazon Linux 2023 (AL2023) and Red Hat Enterprise Linux 9 (RHEL9)
- Adjust variables and playbooks to fit your environment and security requirements

---

For more details, see comments in each file and the documentation in `tf_automation.md`.
