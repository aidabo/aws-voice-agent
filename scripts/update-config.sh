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
STREAMING_ROLE_ARN="arn:aws:iam::$ACCOUNT_ID:role/ai-voice-suite-streaming-role"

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
if [ ! -z "$GHOST_USAGE_API_URL" ]; then
    COMMON_ENV="$COMMON_ENV,GHOST_USAGE_API_URL=$GHOST_USAGE_API_URL"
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

update_config() {
    FUNC_NAME=$1
    ENV_VARS=$2
    
    echo "Updating config for $FUNC_NAME..."
    aws lambda update-function-configuration \
        --function-name $FUNC_NAME \
        --environment "Variables={$ENV_VARS}" >/dev/null
}

update_config "ai-llm" "$COMMON_ENV"
update_config "ai-translate" "$COMMON_ENV"
update_config "ai-tts" "$COMMON_ENV,AUDIO_BUCKET=$AUDIO_BUCKET"
update_config "ai-stt-auth" "$COMMON_ENV,STREAMING_ROLE_ARN=$STREAMING_ROLE_ARN"
update_config "ai-stt-file" "$COMMON_ENV,TRANSCRIPTS_BUCKET=$TRANSCRIPTS_BUCKET"
update_config "ai-ghost-webhook" "$COMMON_ENV,AUDIO_BUCKET=$AUDIO_BUCKET"
update_config "ai-authorizer" "$COMMON_ENV"

echo "Configuration Updated."
