IMAGE_NAME="calculadora-swift"
docker build -f leticia.Dockerfile -t $IMAGE_NAME . || { echo "Erro durante a build:"; exit 1; }
docker rm -f calculadora-api 2>/dev/null || true
docker run -d --name calculadora-api -p 8080:8080 $IMAGE_NAME