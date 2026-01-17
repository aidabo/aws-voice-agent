#!/bin/bash

DOMAIN="api.60-think.com"
API_URL="https://$DOMAIN"
MAX_RETRIES=60  # 1 hour (60 * 1 min)
SLEEP_SEC=60
REPORT_FILE="final_verification_result.md"

echo "# Final API Verification Report" > $REPORT_FILE
echo "Target: $API_URL" >> $REPORT_FILE
echo "Started monitoring at: $(date)" >> $REPORT_FILE
echo "" >> $REPORT_FILE

echo "Starting DNS verification loop for $DOMAIN..."

for ((i=1; i<=MAX_RETRIES; i++)); do
    echo "Attempt $i of $MAX_RETRIES..."
    
    # Try to resolve IP
    if getent hosts $DOMAIN > /dev/null; then
        echo "✅ DNS Resolved at $(date)!" >> $REPORT_FILE
        echo "IP: $(getent hosts $DOMAIN | awk '{print $1}')" >> $REPORT_FILE
        echo "" >> $REPORT_FILE
        
        echo "Running API Tests..."
        # Run the test script and append output to report
        ./scripts/test-api.sh $API_URL >> $REPORT_FILE 2>&1
        
        echo "" >> $REPORT_FILE
        echo "Verification Complete at $(date)" >> $REPORT_FILE
        exit 0
    else
        echo "Waiting for DNS propagation..."
    fi
    
    sleep $SLEEP_SEC
done

echo "❌ Timeout requesting DNS resolution after $MAX_RETRIES attempts." >> $REPORT_FILE
exit 1
