#!/bin/bash
set -e
if [ -f .env.production ]; then
    export $(grep -v '^#' .env.production | xargs)
fi
AWS_REGION=${AWS_REGION:-ap-northeast-1}
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ROLE_ARN="arn:aws:iam::$ACCOUNT_ID:role/ai-voice-suite-lambda-role"
IMAGE_URI="$ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/ai-voice-suite:latest"

echo "Creating ai-authorizer (Default CMD)..."
aws lambda create-function \
    --function-name ai-authorizer \
    --package-type Image \
    --code ImageUri=$IMAGE_URI \
    --role $ROLE_ARN \
    --environment "Variables={GHOST_ADMIN_API_KEY=$GHOST_ADMIN_API_KEY}" \
    --timeout 30 \
    --memory-size 128 \
    --architectures arm64 >/dev/null

echo "Done."
