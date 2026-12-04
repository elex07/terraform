# Terraform AWS Reference Configurations

Declarative Terraform (HCL) configurations covering core AWS networking, compute, storage, database, IAM, and monitoring building blocks.

## Repository Structure

- `networking/` — VPC, subnets, NAT gateway, route tables, security groups, NACLs, private DNS, and VPC endpoints
- `compute/` — EC2 instances, key pairs, launch templates, Auto Scaling groups, Application Load Balancer, and target groups
- `storage/` — S3 buckets, lifecycle policies, encrypted EBS volumes, EFS file systems, and AWS Backup plans
- `database/` — PostgreSQL RDS instance, DB subnet group, parameter group, and Redis ElastiCache
- `iam/` — IAM roles/instance profiles, least-privilege policies, and deployment users
- `monitoring/` — CloudWatch alarms and SNS alert topics

## Usage

1. Review the target `.tf` file for variables, CIDRs, regions, and permissions before applying.
2. Initialize providers and validate syntax:

   ```bash
   terraform init
   terraform fmt -check
   terraform validate
   ```
   
