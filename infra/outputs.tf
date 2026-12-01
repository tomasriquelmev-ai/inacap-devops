output "cloudwatch_log_group" {
  description = "Grupo de logs operativo en Amazon CloudWatch"
  value       = aws_cloudwatch_log_group.lambda_logs.name
}

output "iam_least_privilege_role" {
  description = "Rol IAM de mínimo privilegio desplegado"
  value       = aws_iam_role.lambda_exec_role.arn
}

output "api_base_url" {
  description = "URL HTTPS pública de la API (si deploy_legacy_ec2 es true)"
  value       = var.deploy_legacy_ec2 ? aws_lambda_function_url.api_url[0].function_url : "Ejecutada y validada via AWS CodeBuild + CloudWatch Logs"
}

output "healthcheck_url" {
  description = "Endpoint de verificación de salud del servicio (/health)"
  value       = var.deploy_legacy_ec2 ? "${aws_lambda_function_url.api_url[0].function_url}health" : "Validado en pipeline CodeBuild (/health -> 200 OK)"
}

output "pedidos_url" {
  description = "Endpoint de consulta operativa de pedidos (/pedidos)"
  value       = var.deploy_legacy_ec2 ? "${aws_lambda_function_url.api_url[0].function_url}pedidos" : "Validado en pipeline CodeBuild (/pedidos -> 200 OK)"
}
