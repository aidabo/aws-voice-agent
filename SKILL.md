---
name: ai-voice-suite
description: A comprehensive suite of AI voice and text tools including Text-to-Speech (TTS), Multi-language Translation, Speech-to-Text (STT), and LLM generation.
---

# AI Voice Suite Skill

The **AI Voice Suite** provides a unified API for integrating advanced voice and text capabilities into your applications. It abstracts the complexity of providers (AWS Polly, Transcribe, DeepSeek, Google Gemini) into simple REST endpoints.

## Configuration

To use this skill, ensure your environment is configured with the following credentials:
- **Base URL**: `https://api.60-think.com`
- **Auth Header**: `x-api-key: <YOUR_CLIENT_API_KEY>`

*Note: The API Key is distributed securely via the project's `.env.production` file.*

## Capabilities

### 1. Text-to-Speech (TTS)
Generates high-quality speech audio from text using AWS neural voices.

- **Endpoint**: `POST /tts`
- **Payload**:
  ```json
  {
    "text": "Hello, welcome to the system.",
    "voice": "Joanna", // Optional (default: Joanna). AWS Voice ID.
    "userId": "1"      // Required for logging
  }
  ```
- **Response**:
  ```json
  {
    "url": "https://s3-bucket.amazonaws.com/audio/12345.mp3"
  }
  ```

### 2. Translation
Translates text between languages using AWS Translate (Neural Machine Translation).

- **Endpoint**: `POST /translate`
- **Payload**:
  ```json
  {
    "text": "Hello world",
    "source": "en", // Source language code (e.g., 'en', 'ja', 'zh')
    "target": "ja", // Target language code
    "userId": "1"
  }
  ```
- **Response**:
  ```json
  {
    "translated": "こんにちは世界"
  }
  ```

### 3. File Speech-to-Text (STT)
Transcribes audio files located at a public URL (or mapped S3/CloudFront URL) into text. Handles long-form audio.

- **Endpoint**: `POST /stt/file`
- **Payload**:
  ```json
  {
    "fileUrl": "https://example.com/audio.mp3",
    "language": "en-US", // Language code (e.g., 'en-US', 'zh-CN')
    "userId": "1"
  }
  ```
- **Response**:
  ```json
  {
    "message": "Job Completed",
    "jobName": "stt-manual-178...",
    "transcript": "Full transcribed text content..."
  }
  ```

### 4. Large Language Model (LLM)
Unified interface for calling various LLMs (DeepSeek, Gemini, GLM).

- **Endpoint**: `POST /llm`
- **Payload**:
  ```json
  {
    "task": "expand", // Task type (optional metadata)
    "prompt": "Explain quantum computing",
    "provider": "gemini", // Options: 'gemini', 'deepseek', 'glm'
    "model": "gemini-2.5-flash", // Specific model ID
    "userId": "1"
  }
  ```
- **Response**:
  ```json
  {
    "result": "Quantum computing is...",
    "provider": "gemini",
    "usage": { "totalTokens": 150 }
  }
  ```

### 5. STT Streaming Authorization
Retrieves temporary AWS credentials (STS) to allow the client to establish a direct WebSocket connection to AWS Transcribe Streaming.

- **Endpoint**: `POST /stt/auth`
- **Payload**:
  ```json
  {
    "userId": "1"
  }
  ```
- **Response**:
  ```json
  {
    "accessKeyId": "ASIA...",
    "secretAccessKey": "wJalr...",
    "sessionToken": "IQoJ...",
    "region": "ap-northeast-1"
  }
  ```
- **Usage**: Use these credentials to sign the WebSocket URL for `wss://transcribestreaming.<region>.amazonaws.com`.

## Integration Examples

### Bash / Curl
```bash
# TTS Generation
curl -X POST https://api.60-think.com/tts \
  -H "x-api-key: $CLIENT_API_KEY" \
  -d '{"text":"Hello", "userId":"1"}'

# Translation
curl -X POST https://api.60-think.com/translate \
  -H "x-api-key: $CLIENT_API_KEY" \
  -d '{"text":"Hello", "source":"en", "target":"es", "userId":"1"}'
```

### Next.js Proxy (Recommended)
For frontend applications, use Next.js Rewrites to proxy requests to avoid exposing the API Key.

**next.config.ts**
```typescript
{
  source: '/api/tts',
  destination: 'https://api.60-think.com/tts'
}
```
**Middleware (Header Injection)**
```typescript
request.headers.set('x-api-key', process.env.API_KEY);
```
