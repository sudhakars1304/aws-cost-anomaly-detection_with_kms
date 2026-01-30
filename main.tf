###################################################
## Cost Anomaly Detection - Organization Level ##
###################################################

module "aws-cost-anomaly" {
  source = "./modules/aws-cost-anomaly"
  account_id = var.account_id
  lambda_function_name = var.lambda_function_name
  tags                        = var.tags
}

module "aws-cost-lambda" {
  source = "./modules/aws-cost-lambda"
  lambda_function_name = var.lambda_function_name
  integration_url      = var.integration_url
  aws_region           = var.aws_region
  account_id           = var.account_id
  sns_topic_arn        = module.aws-cost-anomaly.sns_topic_arn

  tags                 = var.tags
}

