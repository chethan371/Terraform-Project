variable "asg_name" {
  description = "Name of the Auto Scaling Group"
  type        = string
}

variable "rds_db_instance" {
  description = "ID of the RDS instance"
  type        = string
}

variable "alb_target_group" {
  description = "Name of the ALB target group"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
