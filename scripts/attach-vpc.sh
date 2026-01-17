#!/bin/bash
set -e

# Configuration
VPC_ID="vpc-0161ea41a6ad46d21"
SUBNET_IDS="subnet-0c7d52925c71fa5b3,subnet-0e0f82dc4f02f688d" # Using public subnets (though they act private for Lambda without NAT)
SECURITY_GROUP_IDS="sg-08b6f4041f8b71fbd" # SG allowed by legend-ec2-sg
ROLE_NAME="ai-voice-suite-lambda-role"

# Functions to update
FUNCTIONS=("ai-llm" "ai-translate" "ai-tts" "ai-stt-auth" "ai-stt-file" "ai-ghost-webhook")

echo "Starting VPC Attachment process..."

# 1. Update IAM Role Permissions
echo "Attaching AWSLambdaVPCAccessExecutionRole policy to $ROLE_NAME..."
aws iam attach-role-policy \
    --role-name "$ROLE_NAME" \
    --policy-arn "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole" || echo "Policy might already be attached or permission denied."

echo "Waiting 10s for IAM propagation..."
sleep 10

# 2. Update Lambda VPC Config
for func in "${FUNCTIONS[@]}"; do
    echo "Configuring VPC for $func..."
    aws lambda update-function-configuration \
        --function-name "$func" \
        --vpc-config SubnetIds=$SUBNET_IDS,SecurityGroupIds=$SECURITY_GROUP_IDS >/dev/null
    echo "Basic VPC config applied to $func"
done

echo "VPC Attachment Complete. Lambdas are now running in $VPC_ID."
echo "WARNING: Internet access is now disabled for these functions unless a NAT Gateway is configured."
