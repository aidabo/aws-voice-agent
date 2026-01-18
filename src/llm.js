const { GoogleGenerativeAI } = require("@google/generative-ai");
const { logUsage } = require("./utils/logger");

// Lazy load OpenAI
let openai;
async function getOpenAI() {
    if (openai) return openai;
    const { OpenAI } = await import("openai");
    const config = { apiKey: process.env.OPENAI_API_KEY };
    if (process.env.OPENAI_BASE_URL) config.baseURL = process.env.OPENAI_BASE_URL;
    openai = new OpenAI(config);
    return openai;
}

// Lazy load Gemini
let genAI;
function getGemini() {
    if (genAI) return genAI;
    genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);
    return genAI;
}

exports.handler = async (event) => {
    try {
        const body = JSON.parse(event.body || "{}");
        // Allow overriding provider/model via request body, fallback to env, default to openai/gpt-4-turbo
        const provider = body.provider || process.env.LLM_PROVIDER || "openai";
        const modelName = body.model || process.env.LLM_MODEL || (provider === "gemini" ? "gemini-pro" : "gpt-4-turbo");

        const { prompt, task, context, userId, userName } = body;

        if (!userId) {
            return { statusCode: 400, body: JSON.stringify({ error: "Missing required field: user_id" }) };
        }

        // Log Usage
        await logUsage(userId, userName, "llm", { provider, model: modelName, promptLength: prompt ? prompt.length : 0 });

        let systemMsg = "You are a helpful assistant for a blog editor.";
        if (task === 'expand') systemMsg = "Expand these notes into a professional paragraph.";
        if (task === 'headline') systemMsg = "Generate 5 SEO-friendly titles.";

        let content = "";
        let usage = {};

        if (provider === "gemini") {
            const ai = getGemini();
            const model = ai.getGenerativeModel({ model: modelName });

            // Gemini doesn't have system messages in the same way for the basic API, 
            // usually we prepend it to the prompt or use chat history.
            // For simple invoke, prepending is safest.
            const fullPrompt = `${systemMsg}\n\nContext: ${context || ''}\n\nTask: ${prompt}`;

            const result = await model.generateContent(fullPrompt);
            const response = await result.response;
            content = response.text();

            if (response.usageMetadata) {
                usage = {
                    inputTokens: response.usageMetadata.promptTokenCount,
                    outputTokens: response.usageMetadata.candidatesTokenCount,
                    totalTokens: response.usageMetadata.totalTokenCount
                };
            }

        } else {
            // OpenAI Compatible Clients
            let client;
            let options = {
                model: modelName,
                messages: [
                    { role: "system", content: systemMsg },
                    { role: "user", content: `Context: ${context || ''}\n\nTask: ${prompt}` }
                ]
            };

            if (provider === "deepseek") {
                const { OpenAI } = await import("openai");
                client = new OpenAI({
                    apiKey: process.env.DEEPSEEK_API_KEY,
                    baseURL: "https://api.deepseek.com"
                });
            } else if (provider === "qwen") {
                const { OpenAI } = await import("openai");
                client = new OpenAI({
                    apiKey: process.env.QWEN_API_KEY,
                    baseURL: "https://dashscope-intl.aliyuncs.com/compatible-mode/v1"
                });
            } else if (provider === "glm") {
                const { OpenAI } = await import("openai");
                client = new OpenAI({
                    apiKey: process.env.GLM_API_KEY,
                    baseURL: "https://open.bigmodel.cn/api/paas/v4/"
                });
            } else if (provider === "minimax") {
                const { OpenAI } = await import("openai");
                client = new OpenAI({
                    apiKey: process.env.MINIMAX_API_KEY,
                    baseURL: "https://api.minimax.chat/v1"
                });
            } else {
                // Default to OpenAI
                client = await getOpenAI();
            }

            const completion = await client.chat.completions.create(options);
            content = completion.choices[0].message.content;

            if (completion.usage) {
                usage = {
                    inputTokens: completion.usage.prompt_tokens,
                    outputTokens: completion.usage.completion_tokens,
                    totalTokens: completion.usage.total_tokens
                };
            }
        }

        return {
            statusCode: 200,
            body: JSON.stringify({ result: content, provider, model: modelName, usage })
        };
    } catch (e) {
        console.error(e);
        return { statusCode: 500, body: JSON.stringify({ error: e.message }) };
    }
};
