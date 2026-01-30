variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "lambda_role_name" {
  description = "Name of the IAM role for Lambda execution"
  type        = string
  default     = "aws-cost-anomaly-integration-execution-role"
}

variable "lambda_logging_policy_name" {
  description = "Name of the IAM policy for Lambda logging"
  type        = string
  default     = "CostAnomalyLambdaLoggingPolicy"
}


variable "integration_url" {
  description = "URL for the webhook integration"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "sns_topic_arn" {
  description = "ARN of the SNS topic to subscribe to"
  type        = string
}

variable "lambda_runtime" {
  description = "Lambda function runtime"
  type        = string
  default     = "python3.10"
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 60
}

variable "lambda_memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 128
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 400
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}


variable "vpc_subnet_ids" {
  description = "List of subnet IDs for Lambda VPC config"
  type        = list(string)
  default     = []
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs for Lambda VPC config"
  type        = list(string)
  default     = []
}

# KMS configuration
variable "kms_key_deletion_window" {
  description = "The waiting period, specified in number of days for KMS key deletion"
  type        = number
  default     = 7
}

variable "enable_kms_key_rotation" {
  description = "Enable automatic KMS key rotation"
  type        = bool
  default     = true
}

# SQS configuration
variable "dlq_message_retention_seconds" {
  description = "The message retention period for the dead letter queue in seconds"
  type        = number
  default     = 1209600  # 14 days
}
