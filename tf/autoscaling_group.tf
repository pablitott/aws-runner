## Auto Scaling Group for GitLab Runners
# Provides an auto Scaling group for GitLab Runners
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_group
#
# Note: This resource does not support tags with the key "Name". Use the tag block below to add tags to the Auto Scaling group.
#
# You must specify either launch_configuration, launch_template or mixed_instances_policy to configure the instances in the group.
resource "aws_autoscaling_group" "aws_gitlab_runner_asg" {

  name                      = "aws_gitlab_runner_autoscaling"
  availability_zones        = [data.aws_subnet.public_0.availability_zone]
  # vpc_zone_identifier       = [data.aws_subnet.public_0.id]
  region                    = var.aws_region
  force_delete               = true
  force_delete_warm_pool     = true
  health_check_type         = "EC2"
  # protect_from_scale_in     = true # ( By default, the Auto Scaling group can terminate instances that are in the group when scaling in. )
  termination_policies      = ["OldestInstance"]
  # name_prefix               = "aws-gitlab-runner-"
 

  max_size                  = 4
  min_size                  = 1
  desired_capacity          = 1
  # should_replace          = true
  # should_decrement_desired_capacity

  launch_configuration      = null
  capacity_rebalance        = false
  enabled_metrics = []
  default_instance_warmup   = 0
      launch_template { 
        id = aws_launch_template.aws_gitlab_runner_tmpl.id
        version = "$Default"
      }

  # mixed_instances_policy {
  #   instances_distribution {
  #     on_demand_percentage_above_base_capacity = 100
  #     spot_allocation_strategy                 = "lowest-price"
  #     spot_instance_pools                      = 2
  #   }
  #   launch_template {
  #     launch_template_specification {
  #       launch_template_id = aws_launch_template.aws_gitlab_runner_tmpl.id
  #       version            = "$Latest"
  #     }
  #     override {
  #       gitlab_runner_instance_type = "t3.micro"
  #     }
  #     override {
  #       gitlab_runner_instance_type = "t3a.micro"
  #     }
  #   }
  # }
  availability_zone_distribution {
        capacity_distribution_strategy = "balanced-best-effort" 
      }
  capacity_reservation_specification {
      capacity_reservation_preference = "default"
  }

  tag {
    key                 = "Project"
    value               = var.common_tags["Project"]
    propagate_at_launch  = true
  }
  tag {
    key                 = "Responsible"
    value               = var.common_tags["Responsible"]
    propagate_at_launch  = true
  }
  tag {
    key                 = "Environment"
    value               = var.common_tags["Environment"]
    propagate_at_launch  = true
  }

  lifecycle { 
      ignore_changes = [desired_capacity]
    }
}

resource "aws_launch_template" "aws_gitlab_runner_tmpl" {
    # id             = "lt-0a2eaa7e98113adce"
    # name_prefix      = "aws-gitlab-runner-"
    name                = "aws_gitlab_runner_tmpl"
    # TODO: Change the AMI to a variable from packer_ami_name
    image_id            = "ami-0209d523a6e962956"
    instance_type       = var.gitlab_runner_instance_type
    # temporary for testing purposes
    key_name         = aws_key_pair.aws_gitlab_key_pair.key_name

    iam_instance_profile {
      name = aws_iam_instance_profile.gitlab-runner-master-profile.name
    }

    network_interfaces {
      associate_public_ip_address = true
      subnet_id                   = data.aws_subnet.public_0.id
      # delete_on_termination       = true
      device_index                = 0
      security_groups             = [aws_security_group.aws_runner_sg.id]
    }
    lifecycle {
      create_before_destroy = true
    #   prevent_destroy = true
        }
}

# resource "aws_autoscaling_lifecycle_hook" "aws_gitlab_runner_hook" {
#   name                   = "aws-gitlab-runner-hook"
#   autoscaling_group_name = aws_autoscaling_group.aws_gitlab_runner_asg.name
#   lifecycle_transition   = "autoscaling:EC2_INSTANCE_TERMINATING"
#   default_result         = "ABANDON" # Or "CONTINUE"
#   heartbeat_timeout      = 3600
# }