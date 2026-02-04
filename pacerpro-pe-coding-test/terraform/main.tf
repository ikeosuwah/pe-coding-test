terraform {
  required_version = ">= 1.4.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = "pacerpro-web-instance"
  }
}

resource "aws_sns_topic" "alerts" {
  name = "pacerpro-alerts"
}

resource "aws_lambda_function" "restart_ec2" {
  function_name = "restart-ec2-on-alert"
  role          = aws_iam_role.lambda_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.11"

  filename         = "${path.module}/../lambda_function/lambda.zip"
  source_code_hash = filebase64sha256("${path.module}/../lambda_function/lambda.zip")

  environment {
    variables = {
      EC2_INSTANCE_ID = aws_instance.web.id
      SNS_TOPIC_ARN   = aws_sns_topic.alerts.arn
    }
  }

  depends_on = [aws_iam_role_policy.lambda_policy]
}
