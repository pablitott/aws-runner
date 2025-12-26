resource "local_file" "gitlab_runner_config" {
    content = templatefile("./templates/gitlab_runner.tftpl", {
      name = aws_instance.ami_runner[0].tags["Name"]
      url = var.gitlab_runner_url
      token = aws_instance.ami_runner[0].tags["Token"]
      # shell = "sh"
      # tags  = "aws_runner"
      # executor = "instance"

      # plugin = "aws"
      capacity_per_instance = "1"
      max_use_count = "1"
      max_instances = "4" # Maximum number of instances to scale up to

      name = "aws_gitlab_runner_autoscaling"
      profile = "default"
      region = "aws-gov-east-1"
      gitlab_runner_instance_type = var.gitlab_runner_instance_type
      ami = data.aws_ami.aws_ami_base.id
      } 
    )
    filename = "./generated_gitlab_runner_config.toml"
    depends_on = [aws_instance.ami_runner]
  }

# Generate Ansible hosts file using a template
resource "local_file" "ansible_hosts" {
  count = length(var.gitlab_runner_token)
  content  = templatefile(var.ansible_hosts_template, {
      instances = [
        for i in aws_instance.ami_runner : {
          host_ip = i.public_ip,
          host_ip = aws_eip.ami_runner_eip[count.index].public_ip,
          token = i.tags["Token"]
          gitlab_runner_name = i.tags["Name"]
        }
      ]
      gitlab_runner_url = var.gitlab_runner_url
      ssh_public_key_file_name = local_file.private_key.filename,
      ami_runner_username = var.ec2_instance_username,
  })

  filename = var.ansible_hosts_file
  # depends_on = [aws_instance.ami_runner, aws_eip_association.ami_runner_eip_assoc]
}

resource "local_file" "aws_runner_ssh_config" {
  count = length(var.gitlab_runner_token)
  content  = templatefile(var.ssh_config_template, {
      instances = [
        for i in aws_instance.ami_runner : {
          host_ip = aws_eip.ami_runner_eip[count.index].public_ip,
          host_name = "${i.tags["Name"]}",
        }
      ]
  })

  filename = var.ssh_config_file
}
