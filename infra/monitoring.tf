data "aws_caller_identity" "current" {}

# ==============================================================================
# MONITOREO Y AUDITORÍA ARQUITECTURA LEGACY EC2 (Controlada por deploy_legacy_ec2)
# ==============================================================================

# 1. Grupo de Logs Centralizado EC2 en CloudWatch (Criterio 1 / RT-02)
resource "aws_cloudwatch_log_group" "app_logs" {
  count             = var.deploy_legacy_ec2 ? 1 : 0
  name              = "/penaexpress/application"
  retention_in_days = 30

  tags = {
    Name        = "${var.project_name}-app-logs"
    Environment = var.environment
  }
}

# 2. Canal de Notificaciones para Incidentes (Criterio 2 / RF-03)
resource "aws_sns_topic" "alerts" {
  count = var.deploy_legacy_ec2 ? 1 : 0
  name  = "${var.project_name}-incident-alerts"
}

resource "aws_sns_topic_subscription" "email_alert" {
  count     = var.deploy_legacy_ec2 ? 1 : 0
  topic_arn = aws_sns_topic.alerts[0].arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# Alarma 1: Detección temprana de saturación de CPU (Criterio 2 / RT-03)
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  count               = var.deploy_legacy_ec2 ? 1 : 0
  alarm_name          = "${var.project_name}-high-cpu-utilization"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alerta temprana: CPU del servidor PenaExpress supera el 80% durante 2 minutos"
  alarm_actions       = [aws_sns_topic.alerts[0].arn]
  ok_actions          = [aws_sns_topic.alerts[0].arn]

  dimensions = {
    InstanceId = aws_instance.web_server[0].id
  }
}

# Alarma 2: Detección temprana de caída de instancia (Criterio 2 / RF-01)
resource "aws_cloudwatch_metric_alarm" "status_check_failed" {
  count               = var.deploy_legacy_ec2 ? 1 : 0
  alarm_name          = "${var.project_name}-instance-status-check-failed"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  alarm_description   = "Alerta critica: El servidor web de PenaExpress fallo el chequeo de salud"
  alarm_actions       = [aws_sns_topic.alerts[0].arn]

  dimensions = {
    InstanceId = aws_instance.web_server[0].id
  }
}

# 3. Trazabilidad y Auditoría con AWS CloudTrail + S3 Seguro (Criterio 3 / ES-04)
resource "aws_s3_bucket" "cloudtrail_bucket" {
  count         = var.deploy_legacy_ec2 ? 1 : 0
  bucket        = "${var.project_name}-cloudtrail-logs-${random_id.suffix.hex}"
  force_destroy = true

  tags = {
    Name        = "${var.project_name}-cloudtrail-audit"
    Environment = var.environment
  }
}

# Cifrado por defecto del bucket de auditoría
resource "aws_s3_bucket_server_side_encryption_configuration" "ct_encryption" {
  count  = var.deploy_legacy_ec2 ? 1 : 0
  bucket = aws_s3_bucket.cloudtrail_bucket[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Bloqueo estricto de acceso público al bucket de auditoría (Criterio 10 y 11)
resource "aws_s3_bucket_public_access_block" "ct_public_block" {
  count                   = var.deploy_legacy_ec2 ? 1 : 0
  bucket                  = aws_s3_bucket.cloudtrail_bucket[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "cloudtrail_bucket_policy" {
  count  = var.deploy_legacy_ec2 ? 1 : 0
  bucket = aws_s3_bucket.cloudtrail_bucket[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AWSCloudTrailAclCheck"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.cloudtrail_bucket[0].arn
      },
      {
        Sid    = "AWSCloudTrailWrite"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.cloudtrail_bucket[0].arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

resource "aws_cloudtrail" "audit_trail" {
  count                         = var.deploy_legacy_ec2 ? 1 : 0
  name                          = "${var.project_name}-audit-trail"
  s3_bucket_name                = aws_s3_bucket.cloudtrail_bucket[0].id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true

  depends_on = [aws_s3_bucket_policy.cloudtrail_bucket_policy]
}

# ==============================================================================
# 4. MONITOREO Y OBSERVABILIDAD SERVERLESS OPERATIVA (CloudWatch - Criterio 3.4)
# ==============================================================================

# Grupo de logs centralizado de la API de PeñaExpress (Activo en vivo)
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${var.project_name}-pedidos-api"
  retention_in_days = 30

  tags = {
    Name        = "${var.project_name}-api-logs"
    Environment = var.environment
  }
}

# Alarma temprana ante errores de ejecución (Condicionada por SCP de laboratorio)
resource "aws_cloudwatch_metric_alarm" "api_errors_alarm" {
  count               = var.deploy_legacy_ec2 ? 1 : 0
  alarm_name          = "${var.project_name}-api-errors-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "Alerta temprana: Se detectaron errores en la API serverless de PenaExpress"

  dimensions = {
    FunctionName = aws_lambda_function.penaexpress_api[0].function_name
  }
}
