#!/bin/bash
set -e
if [ -f .env.production ]; then
    export $(grep -v '^#' .env.production | xargs)
fi
AWS_REGION=${AWS_REGION:-ap-northeast-1}
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_REPO_Uri="$ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/ai-voice-suite"

aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $ECR_REPO_Uri

docker build --platform linux/amd64 -t ai-voice-suite .
docker tag ai-voice-suite:latest $ECR_REPO_Uri:latest
docker push $ECR_REPO_Uri:latest
echo "Image Pushed!"
