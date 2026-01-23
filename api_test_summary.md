# API Test Summary
Date: Tue Jan 20 17:19:35 JST 2026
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
{"result":"Recursion is a fundamental programming concept where a function solves a problem by calling itself with a simpler or smaller version of the same problem. This approach breaks down complex tasks into more manageable subproblems, continuing until it reaches a base case—a condition that stops the recursion by providing a direct result without further self-reference. For example, calculating a factorial (n!) involves multiplying n by the factorial of (n-1), with the base case being factorial(0) = 1. While recursion can lead to elegant and concise code, especially for tasks like traversing tree structures or implementing algorithms like quicksort, it requires careful design to avoid pitfalls like infinite loops or excessive memory use from deep call stacks. In practice, recursion is a powerful tool that mirrors mathematical induction and is widely used in computer science for its clarity in solving problems that have inherent self-similarity.","provider":"deepseek","model":"deepseek-chat","usage":{"inputTokens":23,"outputTokens":175,"totalTokens":198}}
```
**Duration**: 10538ms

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
{"result":"In response to the task of listing three programming languages, the following widely utilized options are presented: Python, Java, and JavaScript. Python is highly valued for its readability, extensive libraries, and versatility, making it a popular choice for data science, artificial intelligence, and web development. Java, a robust, object-oriented, and platform-independent language, remains a cornerstone for enterprise-level applications, Android development, and large-scale systems. Finally, JavaScript is indispensable for creating dynamic and interactive web front-ends, often complemented by various frameworks for both client-side and server-side development.","provider":"gemini","model":"gemini-2.5-flash","usage":{"inputTokens":22,"outputTokens":120,"totalTokens":1093}}
```
**Duration**: 7730ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/gemini-3-pro-preview:generateContent: [429 Too Many Requests] You exceeded your current quota, please check your plan and billing details. For more information on this error, head to: https://ai.google.dev/gemini-api/docs/rate-limits. To monitor your current usage, head to: https://ai.dev/rate-limit. \n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-3-pro\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-3-pro\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_input_token_count, limit: 0, model: gemini-3-pro\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_input_token_count, limit: 0, model: gemini-3-pro\nPlease retry in 5.917745017s. [{\"@type\":\"type.googleapis.com/google.rpc.Help\",\"links\":[{\"description\":\"Learn more about Gemini API quotas\",\"url\":\"https://ai.google.dev/gemini-api/docs/rate-limits\"}]},{\"@type\":\"type.googleapis.com/google.rpc.QuotaFailure\",\"violations\":[{\"quotaMetric\":\"generativelanguage.googleapis.com/generate_content_free_tier_requests\",\"quotaId\":\"GenerateRequestsPerDayPerProjectPerModel-FreeTier\",\"quotaDimensions\":{\"location\":\"global\",\"model\":\"gemini-3-pro\"}},{\"quotaMetric\":\"generativelanguage.googleapis.com/generate_content_free_tier_requests\",\"quotaId\":\"GenerateRequestsPerMinutePerProjectPerModel-FreeTier\",\"quotaDimensions\":{\"location\":\"global\",\"model\":\"gemini-3-pro\"}},{\"quotaMetric\":\"generativelanguage.googleapis.com/generate_content_free_tier_input_token_count\",\"quotaId\":\"GenerateContentInputTokensPerModelPerMinute-FreeTier\",\"quotaDimensions\":{\"model\":\"gemini-3-pro\",\"location\":\"global\"}},{\"quotaMetric\":\"generativelanguage.googleapis.com/generate_content_free_tier_input_token_count\",\"quotaId\":\"GenerateContentInputTokensPerModelPerDay-FreeTier\",\"quotaDimensions\":{\"location\":\"global\",\"model\":\"gemini-3-pro\"}}]},{\"@type\":\"type.googleapis.com/google.rpc.RetryInfo\",\"retryDelay\":\"5s\"}]"}
```
**Duration**: 244ms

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
{"result":"The capital of China is Beijing, a city with a rich history that spans over 3,000 years and serves as the nation's political, cultural, and educational center. As the capital of the People's Republic of China, Beijing is home to numerous historical landmarks, including the Forbidden City, the Temple of Heaven, and the Summer Palace, which collectively showcase the country's imperial heritage. Beyond its historical significance, Beijing is a modern metropolis that has hosted major international events such as the 2008 Summer Olympics and continues to play a pivotal role in global politics and economics. The city's unique blend of ancient traditions and contemporary development makes it one of the world's most fascinating capitals.","provider":"glm","model":"GLM-4","usage":{"inputTokens":31,"outputTokens":139,"totalTokens":170}}
```
**Duration**: 2485ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-image:generateContent: [429 Too Many Requests] You exceeded your current quota, please check your plan and billing details. For more information on this error, head to: https://ai.google.dev/gemini-api/docs/rate-limits. To monitor your current usage, head to: https://ai.dev/rate-limit. \n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_input_token_count, limit: 0, model: gemini-2.5-flash-preview-image\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-2.5-flash-preview-image\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-2.5-flash-preview-image\nPlease retry in 3.14687424s. [{\"@type\":\"type.googleapis.com/google.rpc.Help\",\"links\":[{\"description\":\"Learn more about Gemini API quotas\",\"url\":\"https://ai.google.dev/gemini-api/docs/rate-limits\"}]},{\"@type\":\"type.googleapis.com/google.rpc.QuotaFailure\",\"violations\":[{\"quotaMetric\":\"generativelanguage.googleapis.com/generate_content_free_tier_input_token_count\",\"quotaId\":\"GenerateContentInputTokensPerModelPerMinute-FreeTier\",\"quotaDimensions\":{\"location\":\"global\",\"model\":\"gemini-2.5-flash-preview-image\"}},{\"quotaMetric\":\"generativelanguage.googleapis.com/generate_content_free_tier_requests\",\"quotaId\":\"GenerateRequestsPerMinutePerProjectPerModel-FreeTier\",\"quotaDimensions\":{\"location\":\"global\",\"model\":\"gemini-2.5-flash-preview-image\"}},{\"quotaMetric\":\"generativelanguage.googleapis.com/generate_content_free_tier_requests\",\"quotaId\":\"GenerateRequestsPerDayPerProjectPerModel-FreeTier\",\"quotaDimensions\":{\"location\":\"global\",\"model\":\"gemini-2.5-flash-preview-image\"}}]},{\"@type\":\"type.googleapis.com/google.rpc.RetryInfo\",\"retryDelay\":\"3s\"}]"}
```
**Duration**: 187ms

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
{"error":"[GoogleGenerativeAI Error]: Error fetching from https://generativelanguage.googleapis.com/v1beta/models/veo-3.0-generate-001:generateContent: [404 Not Found] models/veo-3.0-generate-001 is not found for API version v1beta, or is not supported for generateContent. Call ListModels to see the list of available models and their supported methods."}
```
**Duration**: 189ms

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
{"result":"Certainly, I can assist with that! Based on your request for a joke about APIs, here's one for you:\n\nAn API walks into a bar.\nThe bartender says, \"What can I get you?\"\nThe API replies, \"GET me a beer!\"","provider":"gemini","model":"gemini-2.5-flash","usage":{"inputTokens":22,"outputTokens":56,"totalTokens":1775}}
```
**Duration**: 11127ms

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
{"translated":"60年の経験、数え切れないほどの物語。人生の知恵を分かち合い、素晴らしい伝説を追体験できるあなただけのプラットフォームです。"}
```
**Duration**: 1615ms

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
{"url":"https://legend-file-upload-240805.s3.amazonaws.com/audio/1768897212228.mp3"}
```
**Duration**: 3089ms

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
{"message":"Job Completed","jobName":"stt-manual-1768897214269","transcript":"我的忘年老友大号张二狗蛋,七十年代初时最多五十岁,但他在村里辈分高,很多三十岁以上的人都管他叫二狗带爷爷,可我既不屑于和村里人一起排什么辈分,直呼其不雅的大女儿吧,又有点叫不出口,所以就一直管他叫老汉。老汉是一个极有个性特色的人,他的身材和长相都像电影明星姜文且性情直爽,经常仗义执言,在村中颇有威望。我第一次感到这个老汉与众不同,是由于一件小事,当时生产队给社员分东西,有一张表格,上面列着某某人应分多少分到的人,通常在表上自己名字那一栏按个手印,极少有人会签字。轮到老汉时,他掏出一个木头的截面为正方形的图章,很仔细地对着刻有他那四个字大名的一面看了半天,然后一本正经地盖在表格上,可还是把名字盖得头朝下。我在旁边扑哧一笑,老汉的脸竟然红了。我当时感觉这个老汉挺可爱的,就拿过他的图章看了看,在一个侧面做了个记号,再还给他盖章的时候,把有记号的侧面朝直的上方就不会反了。老汉连声向我道歉"}
```
**Duration**: 21311ms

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
Audio Generated
```
**Duration**: 1629ms

