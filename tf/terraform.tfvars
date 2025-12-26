# Basic configuration variables
project_name = "aws_runner"
gitlab_runer_ami_source = "al2023-ami-2023*"
gitlab_runner_instance_name = "aws_runner-escalable"
ansible_hosts_file = "./generated_ansible_hosts.yaml"
gitlab_runner_name = "aws_runner-master"
gitlab_runner_token = ["glrt-t3_uUjDSHkXDMNVZa7use6J"] # List of GitLab tokens for each runner
gitlab_runner_url = "https://gitlab.sgssnrl.network"
gitlab_runner_instance_type = "t3.micro"
gitlab_runner_environment = "Testing"
