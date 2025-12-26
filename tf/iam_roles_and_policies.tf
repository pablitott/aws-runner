# IAM policies for GitLab Runner User
resource "aws_iam_policy" "user_iam_policy" {
  # TODO: Restrict the Resource ARNs to specific roles instead of using "*"
  name        = "gitlab-runner-IAM-policy"
  description = "IAM policy to handle IAM actions for GitLab Runner"
  policy      = file("json_files/gitlab-runner-iam-policy.json")

  lifecycle {
    create_before_destroy = true
  }  
}

resource "aws_iam_policy" "user_ec2_policy" {
  name        = "gitlab-runner-EC2-policy"
  description = "IAM policy to handle EC2 actions for GitLab Runner"
  policy      = file("json_files/gitlab-runner-ec2-policy.json")

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_iam_policy" "user_tf_backend_policy" {
  name        = "gitlab-runner-tf-backend-policy"
  description = "IAM policy to handle S3 actions for GitLab Runner"
  policy      = file("json_files/gitlab-runner-tf-backend-policy.json")

  lifecycle {
    create_before_destroy = true
  }
}

# IAM policies for GitLab Runner EC2 instances
resource "aws_iam_policy" "ec2_autoscaler_policy" {
  name        = "gitlab-runner-autoscaler-policy"
  description = "IAM policy to handle autoscaler actions for GitLab Runner"
  policy      = file("json_files/gitlab-runner-autoscaler-policy.json")

  lifecycle {
    create_before_destroy = true
  }
}

# Attach policies to the GitLab Runner role
resource "aws_iam_role_policy_attachment" "user_iam_policy_attach" {
  role       = aws_iam_role.gitlab_runner_role.name
  policy_arn = aws_iam_policy.user_iam_policy.arn
}

resource "aws_iam_role_policy_attachment" "user_ec2_policy_attach" {
  role       = aws_iam_role.gitlab_runner_role.name
  policy_arn = aws_iam_policy.user_ec2_policy.arn
}

resource "aws_iam_role_policy_attachment" "user_tf_backend_policy_attach" {
  role       = aws_iam_role.gitlab_runner_role.name
  policy_arn = aws_iam_policy.user_tf_backend_policy.arn
}

# IAM Role for GitLab Runner user (used by the GitLab Runner service itself)
resource "aws_iam_role" "gitlab_runner_role" {
    name               = "gitlab-runner-user-role"
    assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
        {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
            Service = "ec2.amazonaws.com"
        }
        }
    ]
    })
}

# IAM Role for GitLab Runner EC2 instances (for autoscaling)
# This role is assumed by the EC2 instances launched by the GitLab Runner autoscaler
# It needs permissions to interact with EC2 and other AWS services as defined in the policy
resource "aws_iam_role" "gitlab-runner-master-role" {
    name               = "gitlab-runner-master-role"
    assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
        {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
            Service = "ec2.amazonaws.com"
        }
        }
    ]
    })
}
resource "aws_iam_role_policy_attachment" "gitlab_runner_policy_attach" {
  role       = aws_iam_role.gitlab-runner-master-role.name
  policy_arn = aws_iam_policy.ec2_autoscaler_policy.arn
}

# Create an IAM Instance Profile to associate the role with EC2 instances
resource "aws_iam_instance_profile" "gitlab-runner-master-profile" {
  name = "gitlab-runner-master-role"
  role = aws_iam_role.gitlab-runner-master-role.name
}

