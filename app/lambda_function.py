import json
import datetime
import os

# Datos simulados de pedidos e inventario de PenaExpress SpA
PEDIDOS_ACTIVOS = [
    {"pedido_id": "PE-1001", "cliente": "Bodega Central Santiago", "estado": "En ruta", "zona": "RM-Centro"},
    {"pedido_id": "PE-1002", "cliente": "Distribuidora Maipu", "estado": "Entregado", "zona": "RM-Poniente"},
    {"pedido_id": "PE-1003", "cliente": "Comercial Penaflor", "estado": "Preparando", "zona": "RM-Sur"}
]

def lambda_handler(event, context):
    raw_path = event.get("rawPath", "/")
    method = event.get("requestContext", {}).get("http", {}).get("method", "GET")
    timestamp = datetime.datetime.utcnow().isoformat()

    # Log estructurado que se captura automaticamente en Amazon CloudWatch Logs
    print(json.dumps({
        "timestamp": timestamp,
        "service": "PenaExpress API",
        "environment": os.environ.get("ENVIRONMENT", "prod"),
        "method": method,
        "path": raw_path
    }))

    if raw_path == "/health":
        return {
            "statusCode": 200,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({
                "status": "ok",
                "service": "PenaExpress API",
                "version": "2.0-serverless",
                "timestamp": timestamp
            })
        }

    if raw_path == "/pedidos":
        return {
            "statusCode": 200,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({
                "empresa": "PenaExpress SpA",
                "total_pedidos": len(PEDIDOS_ACTIVOS),
                "pedidos": PEDIDOS_ACTIVOS
            })
        }

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "text/html; charset=utf-8"},
        "body": "<h1>PenaExpress SpA - Plataforma Logistica Cloud</h1><p>Endpoints disponibles: <a href='/health'>/health</a> | <a href='/pedidos'>/pedidos</a></p>"
    }
