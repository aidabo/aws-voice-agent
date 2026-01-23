#!/bin/bash
set -e

# Load environment variables
if [ -f .env.production ]; then
    export $(grep -v '^#' .env.production | xargs)
else
    echo ".env.production not found!"
    exit 1
fi

AWS_REGION=${AWS_REGION:-ap-northeast-1}
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_URI="$ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"
REPO_NAME="ai-voice-suite"
IMAGE_URI="$ECR_URI/$REPO_NAME:latest"

echo "Using Account: $ACCOUNT_ID Region: $AWS_REGION"

# 1. Create ECR Repository
echo "Creating ECR Repository..."
aws ecr describe-repositories --repository-names $REPO_NAME >/dev/null 2>&1 || \
    aws ecr create-repository --repository-name $REPO_NAME

# 2. IAM Roles
LAMBDA_ROLE_NAME="ai-voice-suite-lambda-role"
STREAMING_ROLE_NAME="ai-voice-suite-streaming-role"

echo "Creating Lambda Execution Role..."
cat <<EOF > trust-lambda.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "Service": "lambda.amazonaws.com" },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

aws iam get-role --role-name $LAMBDA_ROLE_NAME >/dev/null 2>&1 || \
    aws iam create-role --role-name $LAMBDA_ROLE_NAME --assume-role-policy-document file://trust-lambda.json

echo "Attaching policies to Lambda Execution Role..."
aws iam attach-role-policy --role-name $LAMBDA_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
aws iam attach-role-policy --role-name $LAMBDA_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/AmazonS3FullAccess
aws iam attach-role-policy --role-name $LAMBDA_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/AmazonPollyFullAccess
aws iam attach-role-policy --role-name $LAMBDA_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/AmazonTranscribeFullAccess
aws iam attach-role-policy --role-name $LAMBDA_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/TranslateFullAccess

echo "Waiting for Lambda Role propagation..."
sleep 10

echo "Creating Streaming Role..."
cat <<EOF > trust-streaming.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::$ACCOUNT_ID:role/$LAMBDA_ROLE_NAME" },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

aws iam get-role --role-name $STREAMING_ROLE_NAME >/dev/null 2>&1 || \
    aws iam create-role --role-name $STREAMING_ROLE_NAME --assume-role-policy-document file://trust-streaming.json

aws iam attach-role-policy --role-name $STREAMING_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/AmazonTranscribeFullAccess

LAMBDA_ROLE_ARN="arn:aws:iam::$ACCOUNT_ID:role/$LAMBDA_ROLE_NAME"
STREAMING_ROLE_ARN="arn:aws:iam::$ACCOUNT_ID:role/$STREAMING_ROLE_NAME"

# Wait for role propagation
echo "Waiting for IAM propagation..."
sleep 10

# 3. Build & Push Image
echo "Building and Pushing Docker Image..."
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $ECR_URI
docker build --platform linux/amd64 -t $REPO_NAME .
docker tag $REPO_NAME:latest $IMAGE_URI
docker push $IMAGE_URI

# 4. Create/Update Functions
TIMEOUT=900
MEMORY=512

create_or_update_lambda() {
    FUNC_NAME=$1
    HANDLER=$2
    ENV_VARS=$3

    echo "Deploying $FUNC_NAME..."
    if aws lambda get-function --function-name $FUNC_NAME >/dev/null 2>&1; then
        aws lambda update-function-code --function-name $FUNC_NAME --image-uri $IMAGE_URI >/dev/null
        echo "Waiting for $FUNC_NAME update..."
        aws lambda wait function-updated --function-name $FUNC_NAME
        aws lambda update-function-configuration --function-name $FUNC_NAME --timeout $TIMEOUT --memory-size $MEMORY --environment "Variables={$ENV_VARS}" >/dev/null
    else
        aws lambda create-function \
            --function-name $FUNC_NAME \
            --package-type Image \
            --code ImageUri=$IMAGE_URI \
            --role $LAMBDA_ROLE_ARN \
            --timeout $TIMEOUT \
            --memory-size $MEMORY \
            --environment "Variables={$ENV_VARS}" \
            --image-config Command=$HANDLER
    fi
}

# Common Env
# Map DEEPSEEK_API_KEY to OPENAI_API_KEY for Lambda if present
if [ -z "$OPENAI_API_KEY" ] && [ ! -z "$DEEPSEEK_API_KEY" ]; then
    OPENAI_API_KEY=$DEEPSEEK_API_KEY
fi

COMMON_ENV="OPENAI_API_KEY=$OPENAI_API_KEY"
if [ ! -z "$OPENAI_BASE_URL" ]; then
    COMMON_ENV="$COMMON_ENV,OPENAI_BASE_URL=$OPENAI_BASE_URL"
fi
if [ -z "$OPENAI_BASE_URL" ] && [ ! -z "$DEEPSEEK_API_KEY" ]; then
     COMMON_ENV="$COMMON_ENV,OPENAI_BASE_URL=https://api.deepseek.com"
fi
if [ ! -z "$LLM_MODEL" ]; then
    COMMON_ENV="$COMMON_ENV,LLM_MODEL=$LLM_MODEL"
fi
if [ ! -z "$GEMINI_API_KEY" ]; then
    COMMON_ENV="$COMMON_ENV,GEMINI_API_KEY=$GEMINI_API_KEY"
fi
if [ ! -z "$LLM_PROVIDER" ]; then
    COMMON_ENV="$COMMON_ENV,LLM_PROVIDER=$LLM_PROVIDER"
fi
if [ ! -z "$GHOST_ADMIN_API_KEY" ]; then
    COMMON_ENV="$COMMON_ENV,GHOST_ADMIN_API_KEY=$GHOST_ADMIN_API_KEY"
fi
if [ ! -z "$CLIENT_API_KEY" ]; then
    COMMON_ENV="$COMMON_ENV,CLIENT_API_KEY=$CLIENT_API_KEY"
fi
if [ ! -z "$GLM_API_KEY" ]; then
    COMMON_ENV="$COMMON_ENV,GLM_API_KEY=$GLM_API_KEY"
fi

# Deploy Functions
create_or_update_lambda "ai-llm" "src/llm.handler" "$COMMON_ENV"
create_or_update_lambda "ai-translate" "src/translate.handler" "$COMMON_ENV"
create_or_update_lambda "ai-tts" "src/tts.handler" "$COMMON_ENV,AUDIO_BUCKET=$AUDIO_BUCKET"
create_or_update_lambda "ai-stt-auth" "src/stt-auth.handler" "$COMMON_ENV,STREAMING_ROLE_ARN=$STREAMING_ROLE_ARN"
create_or_update_lambda "ai-stt-file" "src/stt-file-api.handler" "$COMMON_ENV,TRANSCRIPTS_BUCKET=$TRANSCRIPTS_BUCKET"
create_or_update_lambda "ai-ghost-webhook" "src/ghost-webhook.handler" "$COMMON_ENV,AUDIO_BUCKET=$AUDIO_BUCKET"
create_or_update_lambda "ai-authorizer" "src/authorizer.handler" "$COMMON_ENV,GHOST_ADMIN_API_KEY=$GHOST_ADMIN_API_KEY"

echo "Deployment Complete!"
rm trust-lambda.json trust-streaming.json
