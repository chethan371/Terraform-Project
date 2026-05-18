# RDS DB Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = var.db_subnet_ids

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-db-subnet-group"
      Environment = var.environment
    }
  )
}

# RDS DB Instance Parameter Group
resource "aws_db_parameter_group" "main" {
  family = var.db_engine == "postgres" ? "postgres15" : "mysql8.0"
  name   = "${var.project_name}-db-param-group"

  # Example parameters - customize based on your needs
  dynamic "parameter" {
    for_each = var.db_engine == "postgres" ? {
      "max_connections" = "100"
    } : {
      "max_connections" = "100"
      "slow_query_log"  = "1"
    }
    content {
      name  = parameter.key
      value = parameter.value
    }
  }

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-db-param-group"
      Environment = var.environment
    }
  )
}

# RDS DB Instance
resource "aws_db_instance" "main" {
  identifier              = "${var.project_name}-db"
  engine                  = var.db_engine
  engine_version          = var.db_engine_version
  instance_class          = var.db_instance_class
  allocated_storage       = var.db_allocated_storage
  storage_type            = "gp2"
  storage_encrypted       = true
  kms_key_id              = aws_kms_key.rds.arn

  db_subnet_group_name            = aws_db_subnet_group.main.name
  db_name                         = replace("${var.project_name}db", "-", "")
  username                        = var.db_username
  password                        = var.db_password
  publicly_accessible             = false
  vpc_security_group_ids          = var.db_security_group_ids
  parameter_group_name            = aws_db_parameter_group.main.name
  backup_retention_period         = var.environment == "production" ? 30 : 7
  backup_window                   = "03:00-04:00"
  maintenance_window              = "mon:04:00-mon:05:00"
  skip_final_snapshot             = var.environment != "production" ? true : false
  final_snapshot_identifier       = var.environment == "production" ? "${var.project_name}-db-final-snapshot" : null
  copy_tags_to_snapshot           = true
  enable_cloudwatch_logs_exports  = [var.db_engine == "postgres" ? "postgresql" : "error", "general", "slowquery"]
  enable_iam_database_authentication = true
  deletion_protection             = var.environment == "production" ? true : false
  multi_az                        = var.environment == "production" ? true : false

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-db"
      Environment = var.environment
    }
  )

  lifecycle {
    ignore_changes = [password]
  }

  depends_on = [aws_kms_key.rds]
}

# KMS Key for RDS encryption
resource "aws_kms_key" "rds" {
  description             = "KMS key for RDS encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-rds-key"
      Environment = var.environment
    }
  )
}

resource "aws_kms_alias" "rds" {
  name          = "alias/${var.project_name}-rds"
  target_key_id = aws_kms_key.rds.key_id
}

# Enhanced Monitoring Role
resource "aws_iam_role" "rds_monitoring" {
  name = "${var.project_name}-rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-rds-monitoring-role"
      Environment = var.environment
    }
  )
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# Enable Enhanced Monitoring
resource "aws_db_instance_enhanced_monitoring" "main" {
  db_instance_resource_id = aws_db_instance.main.resource_id
  monitoring_role_arn     = aws_iam_role.rds_monitoring.arn
  monitoring_interval     = 60

  depends_on = [aws_iam_role_policy_attachment.rds_monitoring]
}
