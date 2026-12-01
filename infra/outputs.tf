# ==============================================================================
# SALIDAS DE LA API SERVERLESS OPERATIVA (AWS Lambda + Function URL)
# ==============================================================================

output "api_base_url" {
  description = "URL HTTPS pública de la API de PeñaExpress SpA"
  value       = aws_lambda_function_url.api_url.function_url
}

output "healthcheck_url" {
  description = "Endpoint de verificación de salud del servicio (/health)"
  value       = "${aws_lambda_function_url.api_url.function_url}health"
}

output "pedidos_url" {
  description = "Endpoint de consulta operativa de pedidos (/pedidos)"
  value       = "${aws_lambda_function_url.api_url.function_url}pedidos"
}

# ==============================================================================
# SALIDAS LEGACY EC2 (Condicionadas a deploy_legacy_ec2 = true)
# ==============================================================================

output "web_server_public_ip" {
  description = "Dirección IP pública del servidor EC2 (si deploy_legacy_ec2 es true)"
  value       = var.deploy_legacy_ec2 ? aws_instance.web_server[0].public_ip : "No desplegado (Modo Serverless Activo)"
}

output "dynamodb_table_name" {
  description = "Nombre de la tabla DynamoDB de pedidos (si deploy_legacy_ec2 es true)"
  value       = var.deploy_legacy_ec2 ? aws_dynamodb_table.pedidos[0].name : "No desplegado (Modo Serverless Activo)"
}
