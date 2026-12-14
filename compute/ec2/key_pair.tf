terraform {
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  type        = string
  description = "The AWS region to create the key pair in."
  default     = "us-east-1"
}

variable "key_name" {
  type        = string
  description = "The name for the SSH key pair."
  default     = "instance-ssh-key"
}

variable "algorithm" {
  type        = string
  description = "Name of the algorithm to use for key generation."
  default     = "RSA"
}

variable "rsa_bits" {
  type        = number
  description = "Number of bits for RSA key generation."
  default     = 4096
}

resource "tls_private_key" "instance_key" {
  algorithm = var.algorithm
  rsa_bits  = var.rsa_bits
}

resource "aws_key_pair" "generated_key" {
  key_name   = var.key_name
  public_key = tls_private_key.instance_key.public_key_openssh

  tags = {
    Name = var.key_name
  }
}

resource "local_file" "private_key_pem" {
  content         = tls_private_key.instance_key.private_key_pem
  filename        = "${path.module}/${var.key_name}.pem"
  file_permission = "0400"
}

output "key_pair_name" {
  description = "The name of the AWS key pair."
  value       = aws_key_pair.generated_key.key_name
}

output "private_key_filename" {
  description = "The local filename of the generated private key."
  value       = local_file.private_key_pem.filename
}
