#!/bin/bash
set -e

if [ -f .env.production ]; then
    export $(grep -v '^#' .env.production | xargs)
fi

API_URL=$1

if [ -z "$API_URL" ]; then
    echo "Usage: ./scripts/test-api.sh <api_url>"
    echo "Example: ./scripts/test-api.sh https://xyz.execute-api.us-east-1.amazonaws.com"
    exit 1
fi

echo "Testing API at: $API_URL"

REPORT_FILE="api_test_summary.md"

echo "# API Test Summary" > $REPORT_FILE
echo "Date: $(date)" >> $REPORT_FILE
echo "API URL: $API_URL" >> $REPORT_FILE
echo "" >> $REPORT_FILE

run_test() {
    ENDPOINT=$1
    FILE=$2
    NAME=$(basename "$FILE" .json)
    
    echo "## Test: $NAME" >> $REPORT_FILE
    echo "**Endpoint**: \`$ENDPOINT\`" >> $REPORT_FILE
    
    PAYLOAD=$(cat api-test/$FILE)
    echo "**Payload**:" >> $REPORT_FILE
    echo "\`\`\`json" >> $REPORT_FILE
    echo "$PAYLOAD" >> $REPORT_FILE
    echo "\`\`\`" >> $REPORT_FILE
    
    echo "Running $NAME (with Auth)..."
    
    start_time=$(date +%s%3N)
    # Add Authorization header
    response=$(curl -s -X POST "$API_URL$ENDPOINT" \
        -H "Content-Type: application/json" \
        -H "x-api-key: ${CLIENT_API_KEY}" \
        -d @api-test/$FILE)
    end_time=$(date +%s%3N)
    duration=$((end_time - start_time))
    
    echo "**Response**:" >> $REPORT_FILE
    echo "\`\`\`json" >> $REPORT_FILE
    # Try to pretty print if jq is installed, else just raw
    if command -v jq &> /dev/null; then
        echo "$response" | jq . >> $REPORT_FILE 2>&1 || echo "$response" >> $REPORT_FILE
    else
        echo "$response" >> $REPORT_FILE
    fi
    echo "\`\`\`" >> $REPORT_FILE
    echo "**Duration**: ${duration}ms" >> $REPORT_FILE
    echo "" >> $REPORT_FILE
}

# Test Unauthorized Access (First Test Only)
echo "## Test: Unauthorized Access" >> $REPORT_FILE
echo "**Endpoint**: \`/llm\`" >> $REPORT_FILE
echo "**Response (No Header)**:" >> $REPORT_FILE
echo "\`\`\`json" >> $REPORT_FILE
resp_unauth=$(curl -s -X POST "$API_URL/llm" -H "Content-Type: application/json" -d @api-test/llm.json)
echo "$resp_unauth" >> $REPORT_FILE
echo "\`\`\`" >> $REPORT_FILE
echo "" >> $REPORT_FILE

# Run all LLM tests
for f in api-test/llm*.json; do
    run_test "/llm" "$(basename $f)"
done

run_test "/translate" "translate.json"
run_test "/tts" "tts.json"
run_test "/stt/file" "stt.json"
run_test "/webhook" "webhook.json"

echo "API Testing Complete. Report saved to $REPORT_FILE"
cat $REPORT_FILE
