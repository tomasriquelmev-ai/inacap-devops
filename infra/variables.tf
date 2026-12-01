variable "aws_region" {
  description = "Región de AWS donde se desplegará PeñaExpress"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefijo para identificar todos los recursos del proyecto"
  type        = string
  default     = "penaexpress"
}

variable "environment" {
  description = "Ambiente de despliegue (dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "alert_email" {
  description = "Correo electrónico para recibir alertas tempranas de CloudWatch"
  type        = string
  default     = "operaciones@penaexpress.cl"
}

variable "deploy_legacy_ec2" {
  description = "Habilita los recursos EC2/VPC/S3 (en false por defecto para desplegar la arquitectura serverless compatible con SCP de laboratorio)"
  type        = bool
  default     = false
}
