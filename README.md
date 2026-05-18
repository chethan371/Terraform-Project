# Terraform AWS Project

A comprehensive, modular Terraform project for deploying a highly available, scalable application infrastructure on AWS.

## Project Overview

This project provides a complete infrastructure-as-code solution for AWS, organized into reusable modules covering all major AWS services:

- **VPC**: Virtual Private Cloud with public/private subnets across multiple AZs
- **Security Groups**: Network security configuration for ALB, EC2, and RDS
- **Load Balancer**: Application Load Balancer with auto-scaling target group
- **EC2**: Auto Scaling Group with CloudWatch-based auto-scaling policies
- **RDS**: Managed relational database with encryption and monitoring
- **S3**: Secure object storage with versioning and lifecycle policies
- **IAM**: Roles and policies for EC2 and Lambda execution
- **CloudWatch**: Monitoring, logging, and alarming

## Project Structure

```
Terraform-Project/
├── main.tf                          # Main configuration with module definitions
├── variables.tf                     # Root-level variables
├── outputs.tf                       # Root-level outputs
├── provider.tf                      # Provider configuration
├── terraform.tfvars.example         # Example variables file
├── .gitignore                       # Git ignore rules
├── README.md                        # This file
└── modules/
    ├── vpc/                         # VPC and networking
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── security_groups/             # Security groups
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── load_balancer/               # ALB configuration
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── ec2/                         # EC2 Auto Scaling
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── rds/                         # RDS Database
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── s3/                          # S3 Storage
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── iam/                         # IAM Roles and Policies
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── cloudwatch/                  # CloudWatch Monitoring
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

## Prerequisites

- Terraform >= 1.0
- AWS CLI configured with appropriate credentials
- AWS account with necessary permissions

## Getting Started

### 1. Clone the Repository

```bash
git clone <repository-url>
cd Terraform-Project
```

### 2. Create Variables File

Copy the example variables file and customize it:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your specific values:

```hcl
aws_region     = "us-east-1"
environment    = "dev"
project_name   = "my-project"

# Customize other variables as needed
db_password = "YourSecurePassword123!"
# ... other variables
```

### 3. Initialize Terraform

```bash
terraform init
```

This will download the required providers and initialize the backend.

### 4. Plan Deployment

```bash
terraform plan -out=tfplan
```

Review the plan to understand what resources will be created.

### 5. Apply Configuration

```bash
terraform apply tfplan
```

This will create all the resources defined in your Terraform configuration.

### 6. View Outputs

```bash
terraform output
```

This will display important information like:
- ALB DNS name
- RDS endpoint
- S3 bucket name
- etc.

## Module Details

### VPC Module

Creates a Virtual Private Cloud with:
- Public subnets (with internet access)
- Private subnets (with NAT gateway access)
- Internet Gateway
- NAT Gateways (one per AZ for HA)
- Route tables and associations
- VPC Flow Logs for monitoring

**Key Resources**:
- `aws_vpc`
- `aws_subnet` (public & private)
- `aws_internet_gateway`
- `aws_nat_gateway`
- `aws_flow_log`

### Security Groups Module

Manages network security with three security groups:
- **ALB Security Group**: Allows HTTP/HTTPS from anywhere
- **App Security Group**: Allows traffic from ALB
- **RDS Security Group**: Allows database traffic from app servers

**Key Resources**:
- `aws_security_group`
- `aws_security_group_rule`

### Load Balancer Module

Provides an Application Load Balancer with:
- Health checks for target instances
- HTTP listener
- Target group for EC2 instances
- Support for path-based routing

**Key Resources**:
- `aws_lb`
- `aws_lb_target_group`
- `aws_lb_listener`

### EC2 Module

Manages compute with:
- Launch template with Amazon Linux 2 AMI
- Auto Scaling Group with dynamic scaling
- CloudWatch alarms for CPU-based scaling
- User data script for initial setup

**Key Resources**:
- `aws_launch_template`
- `aws_autoscaling_group`
- `aws_cloudwatch_metric_alarm`

### RDS Module

Provides a managed database with:
- DB subnet group for multi-AZ deployment
- Parameter groups for configuration
- Enhanced monitoring
- Encryption with KMS
- Automated backups
- CloudWatch logs exports

**Supported Engines**:
- MySQL
- PostgreSQL
- MariaDB
- Oracle

**Key Resources**:
- `aws_db_instance`
- `aws_db_subnet_group`
- `aws_kms_key`
- `aws_iam_role`

### S3 Module

Creates secure object storage with:
- Versioning capability
- Server-side encryption
- Public access blocking
- Access logging
- Lifecycle policies (transition to IA/Glacier)
- CORS configuration
- Bucket policies for SSL-only access

**Key Resources**:
- `aws_s3_bucket`
- `aws_s3_bucket_versioning`
- `aws_s3_bucket_lifecycle_configuration`
- `aws_s3_bucket_policy`

### IAM Module

Provides identity and access management:
- EC2 instance role with S3, SSM, and CloudWatch permissions
- Lambda execution role with S3 and logging permissions
- Instance profiles
- Policy attachments for managed policies

**Key Resources**:
- `aws_iam_role`
- `aws_iam_role_policy`
- `aws_iam_instance_profile`
- `aws_iam_role_policy_attachment`

### CloudWatch Module

Implements comprehensive monitoring:
- Log groups for application logs
- Alarms for:
  - Unhealthy ALB targets
  - High RDS CPU utilization
  - High database connections
  - Low storage space
  - High response time
- CloudWatch dashboard
- SNS topic for alarm notifications

**Key Resources**:
- `aws_cloudwatch_log_group`
- `aws_cloudwatch_metric_alarm`
- `aws_cloudwatch_dashboard`
- `aws_sns_topic`

## Configuration

### Environment Management

The project supports multiple environments (dev, staging, production):

```bash
# Dev environment
terraform apply -var-file="dev.tfvars"

# Production environment
terraform apply -var-file="prod.tfvars"
```

### State Management

For production use, configure remote state storage:

```hcl
# Uncomment in provider.tf
backend "s3" {
  bucket         = "your-terraform-state-bucket"
  key            = "terraform.tfstate"
  region         = "us-east-1"
  encrypt        = true
  dynamodb_table = "terraform-locks"
}
```

## Common Operations

### Update Infrastructure

```bash
# Plan changes
terraform plan

# Apply changes
terraform apply
```

### Scale EC2 Instances

Modify the `desired_capacity` variable:

```hcl
desired_capacity = 3
```

### Increase Database Storage

Modify the `db_allocated_storage` variable:

```hcl
db_allocated_storage = 50  # Increase from 20 to 50 GB
```

### Destroy Resources

```bash
terraform destroy
```

**Warning**: This will delete all resources managed by Terraform.

## Outputs

The root `outputs.tf` exposes important information:

- `vpc_id`: VPC ID
- `public_subnet_ids`: Public subnet IDs
- `private_subnet_ids`: Private subnet IDs
- `alb_dns_name`: ALB DNS name (use this to access your application)
- `alb_arn`: ALB ARN
- `asg_name`: Auto Scaling Group name
- `rds_endpoint`: RDS endpoint
- `rds_db_name`: Database name
- `s3_bucket_name`: S3 bucket name
- `app_security_group_id`: App security group ID
- `rds_security_group_id`: RDS security group ID
- `instance_profile_name`: EC2 instance profile name

## Best Practices Implemented

1. **High Availability**: Multi-AZ deployment with load balancing
2. **Security**: 
   - Encryption at rest (S3, RDS with KMS)
   - Encryption in transit (SSL/TLS)
   - Security groups with least privilege
   - IAM roles instead of access keys
   - VPC Flow Logs
3. **Scalability**: Auto Scaling Group with dynamic scaling policies
4. **Monitoring**: CloudWatch alarms and dashboards
5. **Cost Optimization**: Lifecycle policies for S3, right-sized instances
6. **Disaster Recovery**: Multi-AZ RDS, automated backups
7. **IaC Best Practices**: Modular design, reusable components, variables for customization

## Troubleshooting

### Terraform State Lock

If you encounter a state lock error:

```bash
terraform force-unlock <lock-id>
```

### Module Not Found

Ensure you've run `terraform init`:

```bash
terraform init
```

### Provider Issues

Update provider versions:

```bash
terraform init -upgrade
```

### Sensitive Output Issues

To view sensitive outputs:

```bash
terraform output -json rds_endpoint
```

## Security Considerations

1. **Database Password**: Use AWS Secrets Manager or similar for managing database passwords
2. **Email for Alarms**: Replace placeholder email in CloudWatch module
3. **SSH Access**: Restrict SSH security group rules to your IP
4. **S3 Bucket Names**: S3 bucket names are globally unique; customize accordingly
5. **Production Deployment**: 
   - Enable deletion protection for RDS
   - Use Multi-AZ deployment
   - Configure backups appropriately
   - Set up proper SNS notifications

## Customization

### Add a New Module

1. Create a new directory under `modules/`
2. Add `main.tf`, `variables.tf`, and `outputs.tf`
3. Reference in `main.tf`
4. Add outputs to `outputs.tf`

### Modify Resource Configuration

Edit the appropriate module's `main.tf` file. Changes are typically:
- Instance types
- Subnet sizes
- Backup retention
- Monitoring intervals

## Cleanup

To remove all resources:

```bash
terraform destroy
```

Confirm by typing `yes` when prompted.

## Support & Documentation

- [Terraform Documentation](https://www.terraform.io/docs)
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform AWS Modules](https://github.com/terraform-aws-modules)

## License

This project is provided as-is for educational and development purposes.

## Contributing

1. Test changes in a development environment
2. Document any new variables or outputs
3. Update this README with new features
4. Use consistent formatting and naming conventions

## Version History

- **v1.0.0** (2024): Initial release with core modules for VPC, EC2, RDS, S3, IAM, ALB, and CloudWatch
