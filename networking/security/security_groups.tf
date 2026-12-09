terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "vpc_id" {
  type        = string
  description = "The ID of the VPC where security groups will be created"
}

variable "environment" {
  type        = string
  description = "Environment name (e.g., production, staging)"
  default     = "production"
}

resource "aws_security_group" "web" {
  name        = "${var.environment}-web-sg"
  description = "Least privilege security group for web tier"
  vpc_id      = var.vpc_id

  tags = {
    Name        = "${var.environment}-web-sg"
    Environment = var.environment
    Tier        = "Web"
  }
}

resource "aws_security_group" "app" {
  name        = "${var.environment}-app-sg"
  description = "Least privilege security group for application tier"
  vpc_id      = var.vpc_id

  tags = {
    Name        = "${var.environment}-app-sg"
    Environment = var.environment
    Tier        = "Application"
  }
}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = null
  cidr_ipv4                    = "0.0.0.0/0"
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  description                  = "Allow HTTP traffic from the internet"
}

resource "aws_vpc_security_group_ingress_rule" "web_https" {
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = null
  cidr_ipv4                    = "0.0.0.0/0"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  description                  = "Allow HTTPS traffic from the internet"
}

resource "aws_vpc_security_group_egress_rule" "web_to_app" {
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
  description                  = "Allow outbound traffic from Web to App tier on port 8080"
}

resource "aws_vpc_security_group_ingress_rule" "app_from_web" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
  description                  = "Allow inbound traffic from Web tier only on port 8080"
}

resource "aws_vpc_security_group_egress_rule" "app_egress_all" {
  security_group_id            = aws_security_group.app.id
  cidr_ipv4                    = "0.0.0.0/0"
  ip_protocol                  = "-1"
  description                  = "Allow all outbound traffic for updates and external APIs"
}

output "web_security_group_id" {
  description = "The ID of the web security group"
  value       = aws_security_group.web.id
}

output "app_security_group_id" {
  description = "The ID of the application security group"
  value       = aws_security_group.app.id
}
