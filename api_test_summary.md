# API Test Summary
Date: Sun Jan 18 22:43:52 JST 2026
API URL: https://api.60-think.com

## Test: Unauthorized Access
**Endpoint**: `/llm`
**Response (No Header)**:
```json
{"message":"Unauthorized"}
```

## Test: llm-deepseek
**Endpoint**: `/llm`
**Payload**:
```json
{
    "task": "expand",
    "prompt": "Explain the concept of recursion.",
    "provider": "deepseek",
    "model": "deepseek-chat",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 82ms

## Test: llm-gemini-flash
**Endpoint**: `/llm`
**Payload**:
```json
{
    "task": "expand",
    "prompt": "List 3 programming languages.",
    "provider": "gemini",
    "model": "gemini-2.5-flash",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 69ms

## Test: llm-gemini-pro
**Endpoint**: `/llm`
**Payload**:
```json
{
    "task": "expand",
    "prompt": "Describe the future of AI.",
    "provider": "gemini",
    "model": "gemini-3-pro-preview",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 64ms

## Test: llm-glm
**Endpoint**: `/llm`
**Payload**:
```json
{
    "task": "expand",
    "prompt": "What is the capital of China?",
    "provider": "glm",
    "model": "GLM-4",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 78ms

## Test: llm-nano
**Endpoint**: `/llm`
**Payload**:
```json
{
    "task": "expand",
    "prompt": "Describe a sunset.",
    "provider": "gemini",
    "model": "gemini-2.5-flash-image",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 66ms

## Test: llm-veo
**Endpoint**: `/llm`
**Payload**:
```json
{
    "task": "expand",
    "prompt": "A cat playing piano.",
    "provider": "gemini",
    "model": "veo-3.0-generate-001",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 59ms

## Test: llm
**Endpoint**: `/llm`
**Payload**:
```json
{
    "task": "expand",
    "prompt": "Tell me a joke about APIs",
    "provider": "gemini",
    "model": "gemini-2.5-flash",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 60ms

## Test: translate
**Endpoint**: `/translate`
**Payload**:
```json
{
    "text": "Sixty years of experiences, countless stories. This is your exclusive platform to share life wisdom and relive wonderful legends.",
    "source": "en",
    "target": "ja",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 64ms

## Test: tts
**Endpoint**: `/tts`
**Payload**:
```json
{
    "text": "This is a test of the audio system.",
    "voice": "Joanna",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 64ms

## Test: stt
**Endpoint**: `/stt/file`
**Payload**:
```json
{
    "fileUrl": "https://dnicugzydez8x.cloudfront.net/60-think-prd/2025/11/speech_20251105082319224.mp3",
    "language": "zh-CN",
    "userId": "1"
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 69ms

## Test: webhook
**Endpoint**: `/webhook`
**Payload**:
```json
{
    "post": {
        "current": {
            "title": "New Blog Post",
            "html": "<p>Content with audio need.</p>"
        }
    }
}
```
**Response**:
```json
{"message":"Forbidden"}
```
**Duration**: 74ms

