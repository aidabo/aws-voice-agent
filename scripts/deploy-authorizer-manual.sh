#!/bin/bash
set -e
# Load env
if [ -f .env.production ]; then
    export $(grep -v '^#' .env.production | xargs)
fi

AWS_REGION=${AWS_REGION:-ap-northeast-1}
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ROLE_ARN="arn:aws:iam::$ACCOUNT_ID:role/ai-voice-suite-lambda-role"
IMAGE_URI="$ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/ai-voice-suite:latest"

echo "Deploying ai-authorizer..."
echo "Image: $IMAGE_URI"

# Check if exists
if aws lambda get-function --function-name ai-authorizer >/dev/null 2>&1; then
    echo "Updating ai-authorizer code..."
    aws lambda update-function-code --function-name ai-authorizer --image-uri $IMAGE_URI >/dev/null
    
    echo "Waiting for update..."
    aws lambda wait function-updated --function-name ai-authorizer
    
    echo "Updating config..."
    aws lambda update-function-configuration --function-name ai-authorizer \
        --image-config Command="src/authorizer.handler" \
        --environment "Variables={GHOST_ADMIN_API_KEY=$GHOST_ADMIN_API_KEY,CLIENT_API_KEY=$CLIENT_API_KEY}" >/dev/null
else
    echo "Creating ai-authorizer..."
    aws lambda create-function \
        --function-name ai-authorizer \
        --package-type Image \
        --code ImageUri=$IMAGE_URI \
        --image-config Command="src/authorizer.handler" \
        --role $ROLE_ARN \
        --environment "Variables={GHOST_ADMIN_API_KEY=$GHOST_ADMIN_API_KEY,CLIENT_API_KEY=$CLIENT_API_KEY}" \
        --timeout 30 \
        --memory-size 128 \
        --architectures x86_64 >/dev/null
fi

echo "ai-authorizer deployed successfully."
