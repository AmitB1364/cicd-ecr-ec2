#!/bin/bash
set -euo pipefail

AWS_REGION="ap-south-1"
ECR_REPO="931033176841.dkr.ecr.ap-south-1.amazonaws.com/cicd-ecr-ec2"
IMAGE_URI="${ECR_REPO}:latest"
CONTAINER_NAME="cicd-ecr-ec2"

# 1. Authenticate Docker to Amazon ECR using EC2 instance role
aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "${ECR_REPO%%/*}"
docker pull "$IMAGE_URI"

# 2. Pull the latest image
docker pull "$IMAGE_URI"

# 3. Stop and remove previous container if running
if docker ps -a --format '{{.Names}}' | grep -Eq "^${CONTAINER_NAME}\$"; then
  docker stop "$CONTAINER_NAME" || true
  docker rm "$CONTAINER_NAME" || true
fi

# 4. Run the new container
docker run -d --name "$CONTAINER_NAME" -p 80:80 --restart unless-stopped "$IMAGE_URI"
