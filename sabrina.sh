#!/bin/bash

set -e
docker build -t calculadora-swift-sabrina -f sabrina.Dockerfile .
docker rm -f calculadora-api-run 2>/dev/null || true
docker run -d --name calculadora-api-run -p 8080:8080 calculadora-swift-sabrina