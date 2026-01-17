#!/bin/bash
set -e
if [ -f .env.production ]; then
    export $(grep -v '^#' .env.production | xargs)
fi

API_URL="https://api.60-think.com"
API_KEY=$CLIENT_API_KEY

echo "Testing User ID Validation..."

check_400() {
    ENDPOINT=$1
    PAYLOAD=$2
    NAME=$3
    
    echo "Testing $NAME ($ENDPOINT)..."
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$API_URL$ENDPOINT" \
        -H "Content-Type: application/json" \
        -H "x-api-key: $API_KEY" \
        -d "$PAYLOAD")
    
    if [ "$RESPONSE" == "400" ]; then
        echo "✅ Passed: Got 400 as expected."
    else
        echo "❌ Failed: Expected 400, got $RESPONSE"
        exit 1
    fi
}

# LLM
check_400 "/llm" '{"prompt":"test"}' "LLM (Missing userId)"

# Translate
check_400 "/translate" '{"text":"hello"}' "Translate (Missing userId)"

# TTS
check_400 "/tts" '{"text":"hello"}' "TTS (Missing userId)"

# STT File
check_400 "/stt/file" '{"fileUrl":"http://example.com/file.mp3"}' "STT File (Missing userId)"

# STT Auth
check_400 "/stt/auth" '{}' "STT Auth (Missing userId)"

echo "All validation tests passed!"
