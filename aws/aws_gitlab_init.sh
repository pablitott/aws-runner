unset $(printenv | grep "^AWS_" | awk -F'=' '{print $1}')
# test using a specific profile and region
# aws-runner is a user with minimum permissions to run the gitlab-runner instance
# us-gov-east-1 is the region where the resources will be created
# change as needed
export AWS_PROFILE=aws-runner
export AWS_REGION=us-gov-east-1
export AWS_DEFAULT_REGION=$AWS_REGION
. aws/aws_init.sh
. aws/aws_configure.sh

terraform -chdir=tf init -reconfigure
terraform -chdir=tf apply -destroy -target aws_instance.ami_runner -target aws_autoscaling_group.aws_gitlab_runner_asg -auto-approve
terraform -chdir=tf apply -auto-approve

# perform an syntax check, but do not execute the playbook
# needs to the tf step before to generate the inventory file
# must change to ansible dir because of relative includes in tf/generated_ansible_hosts.yaml

cd ansible
ansible-playbook main.yaml -i ../tf/generated_ansible_hosts.yaml -t runner
cd ..

echo "All tools installed correctly"



