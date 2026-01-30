# IAM Role for Lambda Execution- Trust relationship
resource "aws_iam_role" "integration_lambda_exec_role" {
  name = var.lambda_role_name
  path = "/"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = { Service = "lambda.amazonaws.com" }
        Action = "sts:AssumeRole"
      }
    ]
  })
  tags = var.tags
}

# IAM Policy for Lambda logging permissions
resource "aws_iam_policy" "lambda_logging_policy" {
  name        = var.lambda_logging_policy_name
  description = "Policy for Lambda function CloudWatch logging permissions"
  path        = "/"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "LambdaLoggingPermissions"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:${var.account_id}:log-group:/aws/lambda/${var.lambda_function_name}:*"
      }
    ]
  })
  tags = var.tags
}

# KMS key for SQS Dead Letter Queue encryption
resource "aws_kms_key" "lambda_dlq_key" {
  description             = "KMS key for Lambda DLQ SQS queue encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "lambda-dlq-key-policy"
    Statement = [
      {
        Sid    = "Allow administration of the key"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow SQS service to use the key"
        Effect = "Allow"
        Principal = {
          Service = "sqs.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:GetKeyPolicy",
          "kms:DescribeKey"
        ]
        Resource = "*"
      },
      {
        Sid    = "Allow Lambda service to use the key for DLQ"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
      }
    ]
  })

  tags = var.tags
}

# KMS key alias for better identification
resource "aws_kms_alias" "lambda_dlq_key_alias" {
  name          = "alias/${var.lambda_function_name}-dlq-key"
  target_key_id = aws_kms_key.lambda_dlq_key.key_id
}

# KMS key for CloudWatch Logs encryption
resource "aws_kms_key" "cloudwatch_log_key" {
  description             = "KMS key for CloudWatch Log Group encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "cloudwatch-logs-key-policy"
    Statement = [
      {
        Sid    = "Allow administration of the key"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow CloudWatch Logs to use the key"
        Effect = "Allow"
        Principal = {
          Service = "logs.${var.aws_region}.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
        Condition = {
          ArnEquals = {
            "kms:EncryptionContext:aws:logs:arn" = "arn:aws:logs:${var.aws_region}:${var.account_id}:log-group:/aws/lambda/${var.lambda_function_name}"
          }
        }
      }
    ]
  })

  tags = var.tags
}

# KMS key alias for CloudWatch Logs
resource "aws_kms_alias" "cloudwatch_log_key_alias" {
  name          = "alias/${var.lambda_function_name}-logs-key"
  target_key_id = aws_kms_key.cloudwatch_log_key.key_id
}

# SQS Dead Letter Queue for Lambda failures
resource "aws_sqs_queue" "lambda_dlq" {
  name                       = "${var.lambda_function_name}-dlq"
  kms_master_key_id          = aws_kms_key.lambda_dlq_key.arn
  message_retention_seconds  = 1209600  # 14 days
  visibility_timeout_seconds = 300      # 5 minutes

  # Enable server-side encryption
  kms_data_key_reuse_period_seconds = 300

  tags = var.tags
}

# SQS Queue Policy (optional - for additional access control)
resource "aws_sqs_queue_policy" "lambda_dlq_policy" {
  queue_url = aws_sqs_queue.lambda_dlq.id

  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "lambda-dlq-policy"
    Statement = [
      {
        Sid    = "AllowLambdaServiceToSendMessage"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = [
          "sqs:SendMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = aws_sqs_queue.lambda_dlq.arn
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.account_id
          }
        }
      }
    ]
  })
}

# IAM Policy for Lambda to access SQS DLQ (add this to your existing IAM policies)
resource "aws_iam_policy" "lambda_sqs_dlq_policy" {
  name        = "${var.lambda_function_name}-sqs-dlq-policy"
  description = "Policy for Lambda function to send messages to SQS DLQ"
  path        = "/"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "LambdaSQSDLQPermissions"
        Effect = "Allow"
        Action = [
          "sqs:SendMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = aws_sqs_queue.lambda_dlq.arn
      },
      {
        Sid    = "LambdaKMSPermissionsForSQS"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = aws_kms_key.lambda_dlq_key.arn
      }
    ]
  })

  tags = var.tags
}

# Attach SQS DLQ policy to Lambda execution role
resource "aws_iam_role_policy_attachment" "lambda_sqs_dlq_attachment" {
  role       = aws_iam_role.integration_lambda_exec_role.name
  policy_arn = aws_iam_policy.lambda_sqs_dlq_policy.arn
}

# IAM Policy for Lambda to access CloudWatch Logs KMS key
resource "aws_iam_policy" "lambda_cloudwatch_kms_policy" {
  name        = "${var.lambda_function_name}-cloudwatch-kms-policy"
  description = "Policy for Lambda function to use CloudWatch Logs KMS key"
  path        = "/"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "LambdaCloudWatchKMSPermissions"
        Effect = "Allow"
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = aws_kms_key.cloudwatch_log_key.arn
      }
    ]
  })

  tags = var.tags
}

# Attach CloudWatch KMS policy to Lambda execution role
resource "aws_iam_role_policy_attachment" "lambda_cloudwatch_kms_attachment" {
  role       = aws_iam_role.integration_lambda_exec_role.name
  policy_arn = aws_iam_policy.lambda_cloudwatch_kms_policy.arn
}


# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "lambda_logging_attachment" {
  role       = aws_iam_role.integration_lambda_exec_role.name
  policy_arn = aws_iam_policy.lambda_logging_policy.arn
}

# CloudWatch Log Group for Lambda
resource "aws_cloudwatch_log_group" "integration_lambda_loggroup" {
  name              = "/aws/lambda/${var.lambda_function_name}"
  retention_in_days = var.log_retention_days
  # kms_key_id        = aws_kms_key.cloudwatch_log_key.arn
  tags              = var.tags
  #depends_on        = [aws_kms_key.cloudwatch_log_key]
}

# Lambda function code archive
data "archive_file" "integration_lambda_zip" {
  type        = "zip"
  output_path = "${path.module}/integration_lambda.zip"
  source {
    content  = file("${path.module}/script/index.py")
    filename = "index.py"
  }
}

# Lambda Function
resource "aws_lambda_function" "integration_lambda" {
  function_name = var.lambda_function_name
  handler       = "index.lambda_handler"
  runtime       = var.lambda_runtime
  role          = aws_iam_role.integration_lambda_exec_role.arn
  filename      = data.archive_file.integration_lambda_zip.output_path
  timeout       = var.lambda_timeout
  memory_size   = var.lambda_memory_size
  environment {
    variables = {
      IntegrationURL = var.integration_url
    }
  }

  dead_letter_config {
    target_arn = aws_sqs_queue.lambda_dlq.arn
  }

  # VPC configuration
  vpc_config {
    subnet_ids         = var.vpc_subnet_ids
    security_group_ids = var.vpc_security_group_ids
  }

  # X-Ray tracing
  tracing_config {
    mode = "Active"
  }

  depends_on = [
    aws_iam_role.integration_lambda_exec_role,
    aws_cloudwatch_log_group.integration_lambda_loggroup,
    aws_iam_role_policy_attachment.lambda_sqs_dlq_attachment,
    aws_iam_role_policy_attachment.lambda_cloudwatch_kms_attachment
  ]
  tags = var.tags
}

# Lambda Permission for SNS
resource "aws_lambda_permission" "allow_sns" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.integration_lambda.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = var.sns_topic_arn
}

# SNS Subscription to Lambda
resource "aws_sns_topic_subscription" "lambda_sns_subscription" {
  topic_arn = var.sns_topic_arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.integration_lambda.arn
}
