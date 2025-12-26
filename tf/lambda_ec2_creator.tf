# Terraform configuration to deploy the Lambda function

resource "aws_lambda_function" "create_ec2_instance" {
  filename         = "create_ec2_instance.zip"
  function_name    = "create-ec2-instance"
  role            = aws_iam_role.lambda_ec2_role.arn
  handler         = "create_ec2_instance.lambda_handler"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  runtime         = "python3.9"
  timeout         = 60

  tags = var.common_tags
}

# Create ZIP file for Lambda deployment
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda/create_ec2_instance.py"
  output_path = "${path.module}/create_ec2_instance.zip"
}

# IAM role for Lambda function
resource "aws_iam_role" "lambda_ec2_role" {
  name = "lambda-ec2-creator-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# IAM policy for Lambda to create EC2 instances
resource "aws_iam_role_policy" "lambda_ec2_policy" {
  name = "lambda-ec2-creator-policy"
  role = aws_iam_role.lambda_ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:RunInstances",
          "ec2:DescribeInstances",
          "ec2:DescribeImages",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:CreateTags"
        ]
        Resource = "*"
      }
    ]
  })
}

# Output the Lambda function ARN
output "lambda_function_arn" {
  value = aws_lambda_function.create_ec2_instance.arn
}

output "lambda_function_name" {
  value = aws_lambda_function.create_ec2_instance.function_name
}