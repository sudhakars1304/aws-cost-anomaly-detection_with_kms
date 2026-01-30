##########################################
## AWS Cost Anomaly Detection Outputs ##
##########################################
output "sns_topic_arn" {
  description = "ARN of the SNS topic"
  value       = module.aws-cost-anomaly.sns_topic_arn
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = module.aws-cost-lambda.lambda_function_arn
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = module.aws-cost-lambda.lambda_function_name
}

