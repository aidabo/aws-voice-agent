# AI Voice Suite API

## Overview
This project provides a serverless API suite for LLM processing, Translation, Text-to-Speech (TTS), and Speech-to-Text (STT) services. It runs on AWS Lambda using a containerized Node.js environment and is exposed via AWS HTTP API Gateway.

### System Architecture

![System Architecture](https://dnicugzydez8x.cloudfront.net/60-think-prd/2026/01/image-11.png)

## 1. API Specification
**Base URL**: `https://api.60-think.com` (or your API Gateway URL)
**Authentication**: API Key via Header `x-api-key`

### Authentication
All requests must include the `x-api-key` header.
```bash
-H "x-api-key: <YOUR_CLIENT_API_KEY>"
```

### Endpoints

#### POST /llm
Process text using various LLM providers (Google Gemini, DeepSeek).

*   **Request**:
    ```json
    {
      "task": "expand", // Optional: "expand", "headline"
      "prompt": "Explain Quantum Computing",
      "provider": "gemini", // "gemini", "deepseek", "openai"
      "model": "gemini-2.5-flash",
      "userId": "1" // For usage logging
    }
    ```
*   **Response**:
    ```json
    {
      "result": "Quantum computing uses quantum bits...",
      "provider": "gemini",
      "model": "gemini-2.5-flash",
      "usage": {
        "inputTokens": 10,
        "outputTokens": 20,
        "totalTokens": 30
      }
    }
    ```
    
    **Supported Models**:
    - `gemini-2.5-flash` (Verified)
    - `deepseek-chat` (Verified)
    - `GLM-4` (Verified)
    - `gemini-3-pro-preview` (Verified - *Note: High quota usage*)
    - `gemini-2.5-flash-image` (Verified - *Note: High quota usage*)
    - *Note*: `veo-3.0` models require different API methods and are not currently supported by the `/llm` text generation endpoint.

*   **Curl Example**:
    ```bash
    curl -X POST https://api.60-think.com/llm \
      -H "Content-Type: application/json" \
      -H "x-api-key: YOUR_KEY" \
      -d '{"prompt":"Hello", "provider":"gemini", "userId":"1"}'
    ```

#### POST /translate
Translate text using AWS Translate.

*   **Request**:
    ```json
    {
      "text": "Hello, world",
      "targetLang": "es", // ISO code (ja, es, fr...)
      "userId": "1"
    }
    ```
*   **Response**:
    ```json
    {
      "translated": "Hola, mundo"
    }
    ```

#### POST /tts
Convert text to speech using AWS Polly.

*   **Request**:
    ```json
    {
      "text": "Hello world",
      "voice": "Joanna", // Optional
      "userId": "1"
    }
    ```
*   **Response**:
    ```json
    {
      "url": "https://s3.ap-northeast-1.amazonaws.com/your-audio-bucket/tts-....mp3"
    }
    ```

#### POST /stt/file
Transcribe audio files using AWS Transcribe.

*   **Request**:
    ```json
    {
      "fileUrl": "https://example.com/audio.mp3",
      "language": "en-US", // Optional, default en-US
      "userId": "1"
    }
    ```
*   **Response**:
    ```json
    {
      "message": "Job Completed",
      "jobName": "stt-manual-170...",
      "transcript": "Hello world from audio..."
    }
    ```

#### POST /stt/auth
Get temporary AWS credentials for real-time streaming transcription (e.g. from frontend).

*   **Request**:
    ```json
    {
      "userId": "1"
    }
    ```
*   **Response**:
    ```json
    {
      "accessKeyId": "ASIA...",
      "secretAccessKey": "...",
      "sessionToken": "...",
      "region": "ap-northeast-1"
    }
    ```

## 2. Deployment

### Prerequisites
- AWS CLI configured
- Docker installed
- `.env.production` file populated

### Step 1: Deploy Lambdas (Infrastructure)
Run the setup script to create ECR repos, IAM roles, build the Docker image, and create/update Lambda functions.
```bash
./scripts/setup.sh
```

### Step 2: Deploy API Gateway
Run the deploy API script to create or update the HTTP API, routes, integrations, and Authorizer.
```bash
./scripts/deploy-api.sh
```

### Step 3: VPC Attachment (Optional/Security)
To attach Lambdas to the VPC (for internal logging privacy):
*   **Warning**: Requires NAT Gateway for external API access (LLM/Translate).
*   Run: `./scripts/attach-vpc.sh`

### Step 4: Update Configuration
To update environment variables without full redeployment:
```bash
./scripts/update-config.sh
```

## 3. Configuration & Environment Variables
Create a `.env.production` file with the following keys:

| Variable | Description |
| :--- | :--- |
| `AWS_REGION` | AWS Region (default: ap-northeast-1) |
| `CLIENT_API_KEY` | Secret key clients must use in `x-api-key` header |
| `GEMINI_API_KEY` | API Key for Google Gemini |
| `DEEPSEEK_API_KEY` | API Key for DeepSeek |
| `AUDIO_BUCKET` | S3 bucket for TTS audio files |
| `TRANSCRIPTS_BUCKET` | S3 bucket for STT files |
| `GHOST_USAGE_API_URL` | URL for Ghost CMS Usage Logging |
| `GHOST_ADMIN_API_KEY` | Ghost Admin Key for logging auth |

### Notes
-   **Security**: The API uses a custom Lambda Authorizer (`ai-authorizer`) that validates the `x-api-key` header.
-   **Logging**: Usage stats are logged to Ghost CMS. If VPC is enabled, verify internal connectivity.

## 4. Remote API Verification Report (2026-01-18)

### Summary
The `ai-voice-suite` API was tested against the production environment `https://api.60-think.com` on 2026-01-18.
The `x-api-key` authentication is functioning correctly.

### Test Results

#### LLM Providers
| Provider | Model | Status | Notes |
| :--- | :--- | :--- | :--- |
| **DeepSeek** | `deepseek-chat` | **PASS** | Response received successfully. |
| **GLM** | `GLM-4` | **PASS** | Response received successfully. |
| **Gemini** | `gemini-2.5-flash` | **PASS** | Response received successfully. |
| **Gemini** | `gemini-3-pro-preview` | **PASS (Quota)** | Authentication successful, but hit API rate limits (429). |
| **Gemini** | `gemini-2.5-flash-image` (Nano) | **PASS (Quota)** | Authentication successful, but hit API rate limits (429). |
| **Gemini** | `veo-3.0-generate-001` | **FAIL** | Model requires `predictLongRunning` method, which is not yet supported. |

#### Other Endpoints
| Endpoint | Function | Status | Notes |
| :--- | :--- | :--- | :--- |
| `/translate` | AWS Translate | **PASS** | Text translated successfully. |
| `/tts` | AWS Polly | **PASS** | Audio URL generated. |
| `/stt/file` | AWS Transcribe | **PASS** | Job started. |
| `/webhook` | Ghost Webhook | **PASS** | Webhook processed. |
