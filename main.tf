
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.7"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

# AWS PROVIDER
provider "aws" {
  region = local.region
}

# GET LATEST AMAZON LINUX AMI
data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# 1. EC2 INSTANCE
resource "aws_instance" "web" {
  ami           = data.aws_ssm_parameter.ami.value
  instance_type = var.instance_type

  tags = {
    Name        = "${terraform.workspace}-web-server"
    Environment = local.environment
  }
}

# 2. S3 BUCKET
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "app_bucket" {
  bucket = "${terraform.workspace}-app-${random_id.bucket_suffix.hex}"

  tags = {
    Name        = "${terraform.workspace}-app-bucket"
    Environment = local.environment
  }
}

# 3. LAMBDA IAM ROLE
resource "aws_iam_role" "lambda_role" {
  name = "${terraform.workspace}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"

      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# LAMBDA BASIC PERMISSION
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role = aws_iam_role.lambda_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# INLINE PYTHON CODE
data "archive_file" "lambda_zip" {
  type        = "zip"
  output_path = "${path.module}/lambda.zip"

  source {
    content  = <<-EOT
      def lambda_handler(event, context):
          return {
              "statusCode": 200,
              "body": "Hello from Terraform Lambda!"
          }
    EOT

    filename = "lambda_function.py"
  }
}

# 4. LAMBDA FUNCTION
resource "aws_lambda_function" "app_lambda" {
  function_name = "${terraform.workspace}-app-lambda"

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  role    = aws_iam_role.lambda_role.arn
  handler = "lambda_function.lambda_handler"
  runtime = "python3.12"

  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic
  ]

  tags = {
    Environment = local.environment
  }
}

# test comment



