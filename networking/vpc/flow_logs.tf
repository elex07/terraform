terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  type        = string
  description = "AWS region for resources"
  default     = "us-east-1"
}

variable "vpc_id" {
  type        = string
  description = "The ID of the VPC to enable flow logs on"
}

variable "traffic_type" {
  type        = string
  description = "The type of traffic to capture (ACCEPT, REJECT, ALL)"
  default     = "ALL"
}

variable "log_retention_days" {
  type        = number
  description = "Number of days to retain flow logs in CloudWatch"
  default     = 30
}

resource "aws_iam_role" "vpc_flow_log_role" {
  name = "vpc-flow-log-execution-role-${var.vpc_id}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "vpc_flow_log_policy" {
  name = "vpc-flow-log-policy-${var.vpc_id}"
  role = aws_iam_role.vpc_flow_log_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "vpc_flow_log_group" {
  name              = "/aws/vpc-flow-logs/${var.vpc_id}"
  retention_in_days = var.log_retention_days
}

resource "aws_flow_log" "vpc_flow_log" {
  iam_role_arn    = aws_iam_role.vpc_flow_log_role.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_log_group.arn
  traffic_type    = var.traffic_type
  vpc_id          = var.vpc_id

  tags = {
    Name = "vpc-flow-log-${var.vpc_id}"
  }
}

output "flow_log_id" {
  description = "The ID of the VPC Flow Log"
  value       = aws_flow_log.vpc_flow_log.id
}

output "cloudwatch_log_group_name" {
  description = "The name of the CloudWatch Log Group storing the flow logs"
  value       = aws_cloudwatch_log_group.vpc_flow_log_group.name
}
