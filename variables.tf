########################################
# AWS Cost Anomaly Detection Variables
########################################
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-east-1"
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "cost-anomaly-integration"
}

variable "integration_url" {
  description = "Webhook URL for integration"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
