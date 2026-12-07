terraform {
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "vpc_id" {
  type        = string
  description = "The ID of the VPC where the private subnets will be created."
}

variable "app_subnet_cidrs" {
  type        = list(string)
  description = "List of CIDR blocks for the two private application subnets."
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "availability_zones" {
  type        = list(string)
  description = "List of availability zones for the subnets."
  default     = ["us-east-1a", "us-east-1b"]
}

variable "environment" {
  type        = string
  description = "Environment name for tagging."
  default     = "production"
}

resource "aws_subnet" "app_private" {
  count             = 2
  vpc_id            = var.vpc_id
  cidr_block        = var.app_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name        = "${var.environment}-app-private-subnet-${count.index + 1}"
    Environment = var.environment
    Type        = "Private"
  }
}

resource "aws_route_table" "app_private" {
  vpc_id = var.vpc_id

  tags = {
    Name        = "${var.environment}-app-private-rt"
    Environment = var.environment
  }
}

resource "aws_route_table_association" "app_private" {
  count          = 2
  subnet_id      = aws_subnet.app_private[count.index].id
  route_table_id = aws_route_table.app_private.id
}

output "subnet_ids" {
  value       = aws_subnet.app_private[*].id
  description = "The IDs of the newly created private application subnets."
}

output "route_table_id" {
  value       = aws_route_table.app_private.id
  description = "The ID of the private route table."
}
