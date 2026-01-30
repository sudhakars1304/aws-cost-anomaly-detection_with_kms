variable "sns_topic_name" {
  description = "Name for the SNS topic"
  type        = string
  default     = "aws-cost-anomaly"
}

variable "subscription_name" {
  description = "Name for the cost anomaly subscription"
  type        = string
  default     = "cost-anomaly-organization-alert"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "sns_kms_key_arn" {
  description = "KMS key ARN for SNS topic encryption"
  type        = string
  default     = "alias/aws/sns"
}

variable "existing_monitor_name" {
  description = "Name of the existing cost anomaly monitor"
  type        = string
  default     = "Default-service-monitor"
}


variable "anomaly_threshold_amount" {
  description = "Dollar amount threshold to trigger anomaly alerts"
  type        = string
  default     = "100"
}

variable "anomaly_threshold_percentage" {
  description = "Percentage threshold to trigger anomaly alerts"
  type        = string
  default     = "40"
}
