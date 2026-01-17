#!/bin/bash
set -e

# Create output directory
mkdir -p test-results

run_test() {
    FUNC_NAME=$1
    EVENT_FILE=$2
    EVENT_BASENAME=$(basename $EVENT_FILE .json)
    OUTPUT_FILE="test-results/${FUNC_NAME}_${EVENT_BASENAME}.json"

    echo "---------------------------------------------------"
    echo "Testing $FUNC_NAME with $EVENT_FILE..."
    
    aws lambda invoke \
        --function-name $FUNC_NAME \
        --payload fileb://$EVENT_FILE \
        --cli-binary-format raw-in-base64-out \
        $OUTPUT_FILE > /dev/null

    echo "Response:"
    cat $OUTPUT_FILE
    echo "" # New line
}

# Run tests
run_test "ai-llm" "events/llm.json"
run_test "ai-llm" "events/llm-deepseek-v3.json"
run_test "ai-llm" "events/llm-deepseek-r1.json"
run_test "ai-llm" "events/llm-gemini-pro.json"
run_test "ai-llm" "events/llm-gemini-flash.json"
run_test "ai-translate" "events/translate.json"
run_test "ai-tts" "events/tts.json"
run_test "ai-stt-auth" "events/stt-auth.json"
run_test "ai-stt-file" "events/stt-file.json"
run_test "ai-ghost-webhook" "events/ghost-webhook.json"

echo "---------------------------------------------------"
echo "All tests executed. Results saved in test-results/"
