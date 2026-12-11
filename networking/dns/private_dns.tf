terraform {
  required_version = ">= 1.3.0"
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
  description = "The AWS region to create resources in."
  default     = "us-east-1"
}

variable "domain_name" {
  type        = string
  description = "The internal domain name for the private hosted zone."
  default     = "internal.net"
}

variable "vpc_id" {
  type        = string
  description = "The VPC ID to associate with the private hosted zone."
}

resource "aws_route53_zone" "private" {
  name = var.domain_name

  vpc {
    vpc_id = var.vpc_id
  }

  tags = {
    Name        = var.domain_name
    Environment = "Internal"
    ManagedBy   = "Terraform"
  }
}

output "zone_id" {
  description = "The Hosted Zone ID of the private Route53 zone."
  value       = aws_route53_zone.private.zone_id
}

output "zone_name" {
  description = "The name of the private Route53 zone."
  value       = aws_route53_zone.private.name
}
