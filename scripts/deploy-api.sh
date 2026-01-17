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
API_NAME="ai-voice-suite-api"

echo "Deploying API Gateway: $API_NAME in $AWS_REGION for Account $ACCOUNT_ID"

# 1. Create HTTP API
echo "Checking for existing API..."
API_ID=$(aws apigatewayv2 get-apis --query "Items[?Name=='$API_NAME'].ApiId" --output text)

if [ -z "$API_ID" ]; then
    echo "Creating new HTTP API..."
    API_ID=$(aws apigatewayv2 create-api --name $API_NAME --protocol-type HTTP --query ApiId --output text)
else
    echo "Found existing API: $API_ID"
fi

echo "API ID: $API_ID"

# 1b. Create Stage
echo "Checking for \$default stage..."
STAGE_EXISTS=$(aws apigatewayv2 get-stages --api-id $API_ID --query "Items[?StageName=='\$default'].StageName" --output text)

if [ -z "$STAGE_EXISTS" ]; then
    echo "Creating \$default stage with autoDeploy..."
    aws apigatewayv2 create-stage --api-id $API_ID --stage-name '$default' --auto-deploy >/dev/null
else
    echo "Stage \$default exists."
fi

# 2. Setup Integrations and Routes
# Helper function to create integration and route
setup_lambda_integration() {
    ROUTE_KEY=$1
    LAMBDA_FUNC_NAME=$2
    
    LAMBDA_ARN="arn:aws:lambda:$AWS_REGION:$ACCOUNT_ID:function:$LAMBDA_FUNC_NAME"
    
    # Check/Create Integration
    # Simplified: We'll create a new integration or update if we could track IDs. 
    # For now, let's list integrations and see if one exists for this Lambda ARN is tricky in bash without jq complex filtering.
    # We will just create a new one for simplicity or rely on "create-integration".
    # Warning: Repeated runs might create duplicate integrations if not careful.
    # Let's try to find existing integration by URI.
    
    INTEGRATION_ID=$(aws apigatewayv2 get-integrations --api-id $API_ID --query "Items[?IntegrationUri=='$LAMBDA_ARN'].IntegrationId" --output text)
    
    if [ -z "$INTEGRATION_ID" ]; then
        echo "Creating integration for $LAMBDA_FUNC_NAME..."
        INTEGRATION_ID=$(aws apigatewayv2 create-integration \
            --api-id $API_ID \
            --integration-type AWS_PROXY \
            --integration-uri $LAMBDA_ARN \
            --payload-format-version 2.0 \
            --query IntegrationId --output text)
    else
        echo "Integration exists for $LAMBDA_FUNC_NAME ($INTEGRATION_ID)"
    fi

    # Create/Get Authorizer
    # We expect AUTHORIZER_ID to be set globally before calling this function
    if [ -z "$AUTHORIZER_ID" ]; then
        echo "Error: AUTHORIZER_ID is not set."
        exit 1
    fi

    # Check/Create Route
    ROUTE_ID=$(aws apigatewayv2 get-routes --api-id $API_ID --query "Items[?RouteKey=='$ROUTE_KEY'].RouteId" --output text)
    if [ -z "$ROUTE_ID" ]; then
        echo "Creating route $ROUTE_KEY..."
        aws apigatewayv2 create-route \
            --api-id $API_ID \
            --route-key "$ROUTE_KEY" \
            --target "integrations/$INTEGRATION_ID" \
            --authorization-type CUSTOM \
            --authorizer-id $AUTHORIZER_ID >/dev/null
    else
        echo "Route $ROUTE_KEY exists ($ROUTE_ID) - Updating Auth"
        # Update target and auth
        aws apigatewayv2 update-route \
            --api-id $API_ID \
            --route-id $ROUTE_ID \
            --target "integrations/$INTEGRATION_ID" \
            --authorization-type CUSTOM \
            --authorizer-id $AUTHORIZER_ID >/dev/null
    fi

    # Grant Permission to Invoke
    # Normalize function name for statement ID
    STMT_ID="apigateway-${LAMBDA_FUNC_NAME}"
    echo "Granting Lambda invocation permission..."
    aws lambda remove-permission --function-name $LAMBDA_FUNC_NAME --statement-id $STMT_ID >/dev/null 2>&1 || true
    aws lambda add-permission \
        --function-name $LAMBDA_FUNC_NAME \
        --statement-id $STMT_ID \
        --action lambda:InvokeFunction \
        --principal apigateway.amazonaws.com \
        --source-arn "arn:aws:execute-api:$AWS_REGION:$ACCOUNT_ID:$API_ID/*/*" >/dev/null
}


# Setup Authorizer Globally
echo "Checking for Authorizer..."
AUTHORIZER_ID=$(aws apigatewayv2 get-authorizers --api-id $API_ID --query "Items[?Name=='ghost-admin-auth'].AuthorizerId" --output text)
AUTHORIZER_URI="arn:aws:apigateway:$AWS_REGION:lambda:path/2015-03-31/functions/arn:aws:lambda:$AWS_REGION:$ACCOUNT_ID:function:ai-authorizer/invocations"

if [ -z "$AUTHORIZER_ID" ]; then
    echo "Creating Authorizer..."
    AUTHORIZER_ID=$(aws apigatewayv2 create-authorizer \
        --api-id $API_ID \
        --authorizer-type REQUEST \
        --authorizer-uri "$AUTHORIZER_URI" \
        --identity-source '$request.header.x-api-key' \
        --name "ghost-admin-auth" \
        --authorizer-payload-format-version "2.0" \
        --enable-simple-responses \
        --query AuthorizerId --output text)
    
    # Grant Authorizer Lambda Permission
    aws lambda add-permission \
        --function-name ai-authorizer \
        --statement-id "apigateway-authorizer" \
        --action lambda:InvokeFunction \
        --principal apigateway.amazonaws.com \
        --source-arn "arn:aws:execute-api:$AWS_REGION:$ACCOUNT_ID:$API_ID/authorizers/$AUTHORIZER_ID" >/dev/null 2>&1 || true
else
    echo "Updating existing Authorizer: $AUTHORIZER_ID"
    aws apigatewayv2 update-authorizer \
        --api-id $API_ID \
        --authorizer-id $AUTHORIZER_ID \
        --identity-source '$request.header.x-api-key' \
        --authorizer-uri "$AUTHORIZER_URI" \
        --enable-simple-responses >/dev/null
fi

setup_lambda_integration "POST /llm" "ai-llm"
setup_lambda_integration "POST /translate" "ai-translate"
setup_lambda_integration "POST /tts" "ai-tts"
setup_lambda_integration "POST /stt/auth" "ai-stt-auth"
setup_lambda_integration "POST /stt/file" "ai-stt-file"
setup_lambda_integration "POST /webhook" "ai-ghost-webhook"

# 3. Custom Domain (Optional)
if [ ! -z "$DOMAIN_NAME" ] && [ ! -z "$CERTIFICATE_ARN" ]; then
    echo "Configuring Custom Domain: $DOMAIN_NAME"
    
    # Check if domain exists
    DOMAIN_EXISTS=$(aws apigatewayv2 get-domain-names --query "Items[?DomainName=='$DOMAIN_NAME'].DomainName" --output text)
    if [ -z "$DOMAIN_EXISTS" ]; then
        echo "Creating Domain Name..."
        aws apigatewayv2 create-domain-name \
            --domain-name $DOMAIN_NAME \
            --domain-name-configurations CertificateArn=$CERTIFICATE_ARN >/dev/null
    fi
    
    # Create API Mapping
    echo "Creating Base Path Mapping..."
    aws apigatewayv2 create-api-mapping \
        --domain-name $DOMAIN_NAME \
        --api-id $API_ID \
        --stage '$default' >/dev/null 2>&1 || echo "Mapping likely exists."
else
    echo "Skipping Custom Domain setup (DOMAIN_NAME or CERTIFICATE_ARN not set)."
fi

# 4. Export Roles
echo "Exporting IAM Roles to iam-roles-export.json..."
LAMBDA_ROLE_NAME="ai-voice-suite-lambda-role"
STREAMING_ROLE_NAME="ai-voice-suite-streaming-role"

ROLE1=$(aws iam get-role --role-name $LAMBDA_ROLE_NAME --output json)
ROLE2=$(aws iam get-role --role-name $STREAMING_ROLE_NAME --output json)

echo "{ \"lambda_role\": $ROLE1, \"streaming_role\": $ROLE2 }" > iam-roles-export.json

echo "----------------------------------------"
echo "API Deployed Successfully!"
echo "API Endpoint: https://$API_ID.execute-api.$AWS_REGION.amazonaws.com"
echo "----------------------------------------"
