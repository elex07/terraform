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
  description = "The AWS region to deploy resources into."
  default     = "us-east-1"
}

variable "vpc_id" {
  type        = string
  description = "The ID of the VPC where the Network ACL will be created."
}

variable "subnet_ids" {
  type        = list(string)
  description = "List of subnet IDs to associate with this Network ACL."
  default     = []
}

variable "environment" {
  type        = string
  description = "Environment name for tagging."
  default     = "production"
}

resource "aws_network_acl" "stateless_boundary" {
  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  # Inbound Rules (Stateless: Must explicitly allow return traffic for outbounds, and specify source)
  
  # Allow inbound HTTP from anywhere (e.g., public facing tier)
  ingress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 80
    to_port    = 80
  }

  # Allow inbound HTTPS from anywhere
  ingress {
    protocol   = "tcp"
    rule_no    = 110
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }

  # Allow inbound Ephemeral Ports for return traffic from external services
  ingress {
    protocol   = "tcp"
    rule_no    = 120
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }

  # Allow inbound SSH from a specific management CIDR (e.g., VPN or Bastion)
  ingress {
    protocol   = "tcp"
    rule_no    = 130
    action     = "allow"
    cidr_block = "10.0.0.0/16"
    from_port  = 22
    to_port    = 22
  }


  # Outbound Rules (Stateless: Must explicitly allow traffic out AND return traffic in via ephemeral ports)

  # Allow outbound HTTP to anywhere
  egress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 80
    to_port    = 80
  }

  # Allow outbound HTTPS to anywhere (API calls, updates, etc.)
  egress {
    protocol   = "tcp"
    rule_no    = 110
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }

  # Allow outbound Ephemeral Ports for responding to inbound requests (HTTP/HTTPS responses back to clients)
  egress {
    protocol   = "tcp"
    rule_no    = 120
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }

  tags = {
    Name        = "${var.environment}-stateless-acl"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

output "network_acl_id" {
  value       = aws_network_acl.stateless_boundary.id
  description = "The ID of the created Network ACL."
}

output "network_acl_arn" {
  value       = aws_network_acl.stateless_boundary.arn
  description = "The ARN of the created Network ACL."
}
