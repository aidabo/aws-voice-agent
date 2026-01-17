# API Test Summary
Date: Sat Jan 17 22:30:30 JST 2026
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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/gemini-3-pro-preview:generateContent: fetch failed"}
```
**Duration**: 10945ms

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
{"message":"Service Unavailable"}
```
**Duration**: 30232ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-image:generateContent: fetch failed"}
```
**Duration**: 11683ms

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
{"message":"Service Unavailable"}
```
**Duration**: 30175ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/veo-3.0-generate-001:generateContent: fetch failed"}
```
**Duration**: 9989ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent: fetch failed"}
```
**Duration**: 10800ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent: fetch failed"}
```
**Duration**: 10028ms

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
{"message":"Service Unavailable"}
```
**Duration**: 30277ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/gemini-3-pro-preview:generateContent: fetch failed"}
```
**Duration**: 11869ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-image:generateContent: fetch failed"}
```
**Duration**: 10163ms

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
{"message":"Service Unavailable"}
```
**Duration**: 30553ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/veo-3.0-generate-001:generateContent: fetch failed"}
```
**Duration**: 10160ms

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
{"message":"Service Unavailable"}
```
**Duration**: 30283ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent: fetch failed"}
```
**Duration**: 11589ms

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
{"message":"Service Unavailable"}
```
**Duration**: 30135ms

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
{"message":"Service Unavailable"}
```
**Duration**: 28637ms

**Response**:
```json
{"message":"Service Unavailable"}
```
**Duration**: 30276ms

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
{"message":"Service Unavailable"}
```
**Duration**: 30258ms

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
{"message":"Service Unavailable"}
```
**Duration**: 28637ms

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
{"message":"Service Unavailable"}
```
**Duration**: 30501ms

**Response**:
```json
{"message":"Service Unavailable"}
```
**Duration**: 30316ms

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
{"message":"Service Unavailable"}
```
**Duration**: 30224ms

