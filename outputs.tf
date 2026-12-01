
output "workspace" {
  value = terraform.workspace
}

output "environment" {
  value = local.environment
}

output "region" {
  value = local.region
}

output "ec2_instance_id" {
  value = aws_instance.web.id
}

output "ec2_public_ip" {
  value = aws_instance.web.public_ip
}

output "s3_bucket_name" {
  value = aws_s3_bucket.app_bucket.bucket
}

output "lambda_function_name" {
  value = aws_lambda_function.app_lambda.function_name
}

