#!/bin/bash
set -euo pipefail

AWS_REGION="ap-south-1"
ECR_REPO="931033176841.dkr.ecr.ap-south-1.amazonaws.com/my-web-app"
IMAGE_URI="${ECR_REPO}:latest"
CONTAINER_NAME="my-web-app"

aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "${ECR_REPO%%/*}"
docker pull "$IMAGE_URI"

if docker ps -a --format '{{.Names}}' | grep -Eq "^${CONTAINER_NAME}\$"; then
  docker stop "$CONTAINER_NAME" || true
  docker rm "$CONTAINER_NAME" || true
fi

docker run -d --name "$CONTAINER_NAME" -p 80:80 --restart unless-stopped "$IMAGE_URI"
