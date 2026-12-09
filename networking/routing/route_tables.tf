terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "aws_region" {
  type        = string
  description = "The AWS region to deploy resources into"
  default     = "us-east-1"
}

variable "vpc_id" {
  type        = string
  description = "The ID of the VPC where the route tables will be created"
}

variable "internet_gateway_id" {
  type        = string
  description = "The ID of the Internet Gateway for public traffic"
}

variable "nat_gateway_id" {
  type        = string
  description = "The ID of the NAT Gateway for private traffic"
}

variable "environment" {
  type        = string
  description = "Environment name for tagging"
  default     = "production"
}

provider "aws" {
  region = var.aws_region
}

resource "aws_route_table" "public" {
  vpc_id = var.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = var.internet_gateway_id
  }

  tags = {
    Name        = "${var.environment}-public-rt"
    Environment = var.environment
    Tier        = "Public"
  }
}

resource "aws_route_table" "private" {
  vpc_id = var.vpc_id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = var.nat_gateway_id
  }

  tags = {
    Name        = "${var.environment}-private-rt"
    Environment = var.environment
    Tier        = "Private"
  }
}

output "public_route_table_id" {
  description = "The ID of the public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "The ID of the private route table"
  value       = aws_route_table.private.id
}
