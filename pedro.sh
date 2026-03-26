#!/bin/bash
set -e

IMAGE_NAME=calculadora-swift-pedro
CONTAINER_NAME=calculadora-swift-pedro

echo "Removendo container antigo, se existir..."
docker rm -f $CONTAINER_NAME 2>/dev/null || true

echo "Construindo imagem..."
docker build -f pedro.Dockerfile -t $IMAGE_NAME .

echo "Executando container..."
docker run -d \
  --name $CONTAINER_NAME \
  -p 8080:8080 \
  $IMAGE_NAME

echo
echo "Container em execução."
echo "Teste com:"
echo "curl -X POST http://localhost:8080/calcular -H \"Content-Type: application/json\" -d '{\"operador\":\"multiplicacao\",\"op1\":7,\"op2\":6}'"
