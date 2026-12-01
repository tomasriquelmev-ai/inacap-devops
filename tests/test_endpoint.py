import sys
import os
import json

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "app")))
from lambda_function import lambda_handler

def run_tests():
    # Prueba 1: Endpoint raiz /
    res_root = lambda_handler({"rawPath": "/", "requestContext": {"http": {"method": "GET"}}}, None)
    assert res_root["statusCode"] == 200, "Error en endpoint /"
    assert "PenaExpress SpA" in res_root["body"]

    # Prueba 2: Endpoint /health
    res_health = lambda_handler({"rawPath": "/health", "requestContext": {"http": {"method": "GET"}}}, None)
    assert res_health["statusCode"] == 200, "Error en endpoint /health"
    body_health = json.loads(res_health["body"])
    assert body_health["status"] == "ok"

    # Prueba 3: Endpoint /pedidos
    res_pedidos = lambda_handler({"rawPath": "/pedidos", "requestContext": {"http": {"method": "GET"}}}, None)
    assert res_pedidos["statusCode"] == 200, "Error en endpoint /pedidos"
    body_pedidos = json.loads(res_pedidos["body"])
    assert body_pedidos["total_pedidos"] == 3

    print("PRUEBAS FUNCIONALES EXITOSAS: /, /health (200 OK) y /pedidos (3 registros operativos)")

if __name__ == "__main__":
    run_tests()
