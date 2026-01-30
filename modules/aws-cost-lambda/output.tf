output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.integration_lambda.arn
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.integration_lambda.function_name
}

output "lambda_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = aws_iam_role.integration_lambda_exec_role.arn
}




# IAM Role Outputs
output "lambda_execution_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = aws_iam_role.integration_lambda_exec_role.arn
}

output "lambda_execution_role_name" {
  description = "Name of the Lambda execution role"
  value       = aws_iam_role.integration_lambda_exec_role.name
}

# CloudWatch Log Group Outputs
output "cloudwatch_log_group_name" {
  description = "Name of the CloudWatch Log Group"
  value       = aws_cloudwatch_log_group.integration_lambda_loggroup.name
}

output "cloudwatch_log_group_arn" {
  description = "ARN of the CloudWatch Log Group"
  value       = aws_cloudwatch_log_group.integration_lambda_loggroup.arn
}

# KMS Key Outputs
output "lambda_dlq_kms_key_id" {
  description = "ID of the KMS key used for Lambda DLQ encryption"
  value       = aws_kms_key.lambda_dlq_key.key_id
}

output "lambda_dlq_kms_key_arn" {
  description = "ARN of the KMS key used for Lambda DLQ encryption"
  value       = aws_kms_key.lambda_dlq_key.arn
}

output "cloudwatch_log_kms_key_id" {
  description = "ID of the KMS key used for CloudWatch Log Group encryption"
  value       = aws_kms_key.cloudwatch_log_key.key_id
}

output "cloudwatch_log_kms_key_arn" {
  description = "ARN of the KMS key used for CloudWatch Log Group encryption"
  value       = aws_kms_key.cloudwatch_log_key.arn
}

# SQS Dead Letter Queue Outputs
output "lambda_dlq_arn" {
  description = "ARN of the Lambda Dead Letter Queue"
  value       = aws_sqs_queue.lambda_dlq.arn
}

output "lambda_dlq_url" {
  description = "URL of the Lambda Dead Letter Queue"
  value       = aws_sqs_queue.lambda_dlq.url
}

output "lambda_dlq_name" {
  description = "Name of the Lambda Dead Letter Queue"
  value       = aws_sqs_queue.lambda_dlq.name
}

# SNS Subscription Outputs
output "sns_subscription_arn" {
  description = "ARN of the SNS topic subscription"
  value       = aws_sns_topic_subscription.lambda_sns_subscription.arn
}

output "sns_subscription_id" {
  description = "ID of the SNS topic subscription"
  value       = aws_sns_topic_subscription.lambda_sns_subscription.id
}


# IAM Policy Outputs
output "lambda_logging_policy_arn" {
  description = "ARN of the Lambda logging policy"
  value       = aws_iam_policy.lambda_logging_policy.arn
}

output "lambda_logging_policy_name" {
  description = "Name of the Lambda logging policy"
  value       = aws_iam_policy.lambda_logging_policy.name
}

# Lambda Permission Outputs
output "lambda_sns_permission_id" {
  description = "ID of the Lambda permission for SNS"
  value       = aws_lambda_permission.allow_sns.id
}

# Deployment Information
output "lambda_source_code_hash" {
  description = "Base64-encoded SHA256 hash of the Lambda deployment package"
  value       = aws_lambda_function.integration_lambda.source_code_hash
}

output "lambda_last_modified" {
  description = "Date when the Lambda function was last modified"
  value       = aws_lambda_function.integration_lambda.last_modified
}

# Configuration Summary
output "lambda_configuration_summary" {
  description = "Summary of Lambda function configuration"
  value = {
    function_name = aws_lambda_function.integration_lambda.function_name
    runtime       = aws_lambda_function.integration_lambda.runtime
    handler       = aws_lambda_function.integration_lambda.handler
    timeout       = aws_lambda_function.integration_lambda.timeout
    memory_size   = aws_lambda_function.integration_lambda.memory_size
    role_arn      = aws_lambda_function.integration_lambda.role
    dlq_arn       = aws_sqs_queue.lambda_dlq.arn
  }
}


