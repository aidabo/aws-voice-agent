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

        } else if (provider === "deepseek") {
            const { OpenAI } = await import("openai");
            const client = new OpenAI({
                apiKey: process.env.DEEPSEEK_API_KEY,
                baseURL: "https://api.deepseek.com"
            });

            const completion = await client.chat.completions.create({
                model: modelName,
                messages: [
                    { role: "system", content: systemMsg },
                    { role: "user", content: `Context: ${context || ''}\n\nTask: ${prompt}` }
                ]
            });
            content = completion.choices[0].message.content;

        } else {
            // Default to OpenAI
            const client = await getOpenAI();
            const completion = await client.chat.completions.create({
                model: modelName,
                messages: [
                    { role: "system", content: systemMsg },
                    { role: "user", content: `Context: ${context || ''}\n\nTask: ${prompt}` }
                ]
            });
            content = completion.choices[0].message.content;
        }

        return {
            statusCode: 200,
            body: JSON.stringify({ result: content, provider, model: modelName })
        };
    } catch (e) {
        console.error(e);
        return { statusCode: 500, body: JSON.stringify({ error: e.message }) };
    }
};
