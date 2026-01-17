#!/bin/bash
set -e

REGISTRY="lambda-testevent-schemas"

publish_event() {
    FUNC_NAME=$1
    EVENT_NAME=$2
    EVENT_FILE=$3
    
    SCHEMA_NAME="_${FUNC_NAME}-schema"
    
    # Read event JSON and escape it for inclusion in the JSON string
    EVENT_CONTENT=$(cat $EVENT_FILE)
    
    # Construct OpenAPI JSON
    # We use jq to construct the JSON safely
    CONTENT=$(jq -n \
        --arg event_name "$EVENT_NAME" \
        --argjson event_value "$EVENT_CONTENT" \
        '{
            "openapi": "3.0.0",
            "info": {
                "version": "1.0.0",
                "title": "Event"
            },
            "paths": {},
            "components": {
                "examples": {
                    ($event_name): {
                        "value": $event_value
                    }
                }
            }
        }')
    
    echo "Publishing event '$EVENT_NAME' for '$FUNC_NAME'..."

    # Check if schema exists
    if aws schemas describe-schema --registry-name "$REGISTRY" --schema-name "$SCHEMA_NAME" >/dev/null 2>&1; then
        aws schemas update-schema \
            --registry-name "$REGISTRY" \
            --schema-name "$SCHEMA_NAME" \
            --content "$CONTENT" \
            --type OpenApi3 >/dev/null
    else
        aws schemas create-schema \
            --registry-name "$REGISTRY" \
            --schema-name "$SCHEMA_NAME" \
            --content "$CONTENT" \
            --type OpenApi3 >/dev/null
    fi
}

publish_event "ai-llm" "test-expand" "events/llm.json"
publish_event "ai-translate" "test-translate" "events/translate.json"
publish_event "ai-tts" "test-tts" "events/tts.json"
publish_event "ai-stt-auth" "test-auth" "events/stt-auth.json"
publish_event "ai-stt-file" "test-file" "events/stt-file.json"
publish_event "ai-ghost-webhook" "test-webhook" "events/ghost-webhook.json"

echo "All test events published to Console."
