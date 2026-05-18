# VPC Module
module "vpc" {
  source = "./modules/vpc"

  vpc_name              = "${var.project_name}-vpc"
  vpc_cidr              = var.vpc_cidr
  availability_zones    = var.availability_zones
  public_subnet_cidrs   = var.public_subnet_cidrs
  private_subnet_cidrs  = var.private_subnet_cidrs
  environment           = var.environment
  project_name          = var.project_name

  tags = var.common_tags
}

# Security Groups Module
module "security_groups" {
  source = "./modules/security_groups"

  vpc_id                = module.vpc.vpc_id
  project_name          = var.project_name
  environment           = var.environment
  alb_security_group_id = module.load_balancer.alb_security_group_id

  tags = var.common_tags
}

# IAM Module
module "iam" {
  source = "./modules/iam"

  create_iam_roles = var.create_iam_roles
  project_name     = var.project_name
  environment      = var.environment
  s3_bucket_arn    = module.s3.bucket_arn

  tags = var.common_tags
}

# Load Balancer Module
module "load_balancer" {
  source = "./modules/load_balancer"

  vpc_id              = module.vpc.vpc_id
  public_subnet_ids   = module.vpc.public_subnet_ids
  environment         = var.environment
  project_name        = var.project_name

  tags = var.common_tags
}

# Auto Scaling Group with EC2 Instances
module "ec2" {
  source = "./modules/ec2"

  vpc_id                      = module.vpc.vpc_id
  private_subnet_ids          = module.vpc.private_subnet_ids
  security_group_ids          = [module.security_groups.app_security_group_id]
  instance_type               = var.instance_type
  desired_capacity            = var.desired_capacity
  min_capacity                = var.min_capacity
  max_capacity                = var.max_capacity
  environment                 = var.environment
  project_name                = var.project_name
  iam_instance_profile_name   = module.iam.instance_profile_name
  target_group_arn            = module.load_balancer.target_group_arn
  key_pair_name               = ""  # Set this to your EC2 key pair name

  tags = var.common_tags
}

# RDS Database Module
module "rds" {
  source = "./modules/rds"

  db_subnet_ids              = module.vpc.private_subnet_ids
  db_security_group_ids      = [module.security_groups.rds_security_group_id]
  db_engine                  = var.db_engine
  db_engine_version          = var.db_engine_version
  db_instance_class          = var.db_instance_class
  db_allocated_storage       = var.db_allocated_storage
  db_username                = var.db_username
  db_password                = var.db_password
  environment                = var.environment
  project_name               = var.project_name

  tags = var.common_tags

  depends_on = [module.security_groups]
}

# S3 Module
module "s3" {
  source = "./modules/s3"

  bucket_name       = var.s3_bucket_name != "" ? var.s3_bucket_name : "${var.project_name}-${var.environment}-${data.aws_caller_identity.current.account_id}"
  enable_versioning = var.enable_versioning
  environment       = var.environment
  project_name      = var.project_name

  tags = var.common_tags
}

# CloudWatch Module
module "cloudwatch" {
  source = "./modules/cloudwatch"

  asg_name         = module.ec2.asg_name
  rds_db_instance  = module.rds.db_instance_id
  alb_target_group = module.load_balancer.target_group_name
  environment      = var.environment
  project_name     = var.project_name

  tags = var.common_tags
}

# Data source to get current AWS account ID
data "aws_caller_identity" "current" {}
