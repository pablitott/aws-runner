. aws_init.sh  # Source AWS environment variables and credentials

# Initialize Terraform in the 'tf' directory
terraform -chdir=tf init

# Apply Terraform configuration to provision AWS infrastructure (auto-approve skips interactive approval)
terraform -chdir=tf apply -auto-approve

# Run Ansible playbook to configure provisioned instances using the generated inventory
workingdir=$(pwd)
cd $workingdir/ansible
ansible-playbook main.yaml -i ../tf/generated_ansible_hosts.yaml
cd $workingdir

#TODO: Add cleanup function to destroy resources when needed
#TODO: enable terraform output values to be used in ansible inventory


# (Optional) Export Terraform outputs to JSON for further processing
# terraform -chdir=tf output -json > tf/outputs.json

# TODO: add a function to parse the json and generate the ansible inventory file
# (Optional) Generate Ansible inventory from Terraform outputs using a Python script
# python3 tf/generate_ansible_inventory.py