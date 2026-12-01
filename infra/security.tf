# ==============================================================================
# SEGURIDAD ARQUITECTURA LEGACY EC2 (Controlada por flag deploy_legacy_ec2)
# ==============================================================================

# 1. Control de Perímetro: Security Group restrictivo (Criterio 10 / ES-03)
resource "aws_security_group" "web_sg" {
  count       = var.deploy_legacy_ec2 ? 1 : 0
  name        = "${var.project_name}-web-sg"
  description = "Permite solo trafico HTTP entrante y bloquea SSH externo"
  vpc_id      = aws_vpc.main[0].id

  ingress {
    description = "Acceso HTTP para operadores y repartidores"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Nota: No se habilita puerto 22 (SSH). El acceso administrativo se realiza via AWS SSM Session Manager.

  egress {
    description = "Salida controlada para actualizaciones y servicios AWS"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-web-sg"
    Environment = var.environment
  }
}

# 2. Gestión de Secretos sin hardcoding (Criterio 9 / ES-02)
resource "aws_ssm_parameter" "db_api_token" {
  count       = var.deploy_legacy_ec2 ? 1 : 0
  name        = "/${var.project_name}/${var.environment}/api_secret_token"
  description = "Token interno cifrado para autenticacion de servicios PenaExpress"
  type        = "SecureString"
  value       = "PenaExpress-Prod-Token-${random_id.suffix.hex}"

  tags = {
    Environment = var.environment
  }
}

# 3. IAM Role con Principio de Mínimo Privilegio para EC2 (Criterio 8 / ES-01)
resource "aws_iam_role" "ec2_app_role" {
  count = var.deploy_legacy_ec2 ? 1 : 0
  name  = "${var.project_name}-ec2-least-privilege-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "${var.project_name}-ec2-role"
    Environment = var.environment
  }
}

# Política granular EC2: Solo acceso a DynamoDB, SSM y CloudWatch Logs
resource "aws_iam_policy" "ec2_least_privilege_policy" {
  count       = var.deploy_legacy_ec2 ? 1 : 0
  name        = "${var.project_name}-ec2-granular-policy"
  description = "Permisos estrictamente necesarios para la aplicacion PenaExpress en EC2"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DynamoDBPedidosAccess"
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:Query"
        ]
        Resource = aws_dynamodb_table.pedidos[0].arn
      },
      {
        Sid    = "ReadEncryptedParameter"
        Effect = "Allow"
        Action = [
          "ssm:GetParameter"
        ]
        Resource = aws_ssm_parameter.db_api_token[0].arn
      },
      {
        Sid    = "CloudWatchLogsAgent"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:*:log-group:/penaexpress/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_custom_policy" {
  count      = var.deploy_legacy_ec2 ? 1 : 0
  role       = aws_iam_role.ec2_app_role[0].name
  policy_arn = aws_iam_policy.ec2_least_privilege_policy[0].arn
}

resource "aws_iam_role_policy_attachment" "attach_ssm_core" {
  count      = var.deploy_legacy_ec2 ? 1 : 0
  role       = aws_iam_role.ec2_app_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  count = var.deploy_legacy_ec2 ? 1 : 0
  name  = "${var.project_name}-ec2-profile"
  role  = aws_iam_role.ec2_app_role[0].name
}

# ==============================================================================
# 4. SEGURIDAD SERVERLESS OPERATIVA (AWS Lambda Mínimo Privilegio - Criterio 3.3)
# ==============================================================================

resource "aws_iam_role" "lambda_exec_role" {
  name = "${var.project_name}-lambda-least-privilege-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "${var.project_name}-lambda-role"
    Environment = var.environment
  }
}

# Política granular: Solo permite escribir logs en el Log Group específico de la API Lambda
resource "aws_iam_policy" "lambda_logging_policy" {
  name        = "${var.project_name}-lambda-granular-policy"
  description = "Politica de minimo privilegio: escritura unicamente en CloudWatch Logs de la API Lambda"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "WriteCloudWatchLogsOnly"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:*:log-group:/aws/lambda/${var.project_name}-pedidos-api:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_lambda_logs" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = aws_iam_policy.lambda_logging_policy.arn
}
