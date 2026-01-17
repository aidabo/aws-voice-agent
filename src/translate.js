const { TranslateClient, TranslateTextCommand } = require("@aws-sdk/client-translate");
const { logUsage } = require("./utils/logger");
const client = new TranslateClient({ region: process.env.AWS_REGION });

exports.handler = async (event) => {
    try {
        const { text, targetLang, target, userId, userName } = JSON.parse(event.body || "{}");

        if (!userId) {
            return { statusCode: 400, body: JSON.stringify({ error: "Missing required field: user_id" }) };
        }
        const lang = targetLang || target || "es";

        // Log Usage
        await logUsage(userId, userName, "translate", { source: "auto", target: lang, charCount: text ? text.length : 0 });

        const command = new TranslateTextCommand({
            Text: text,
            SourceLanguageCode: "auto",
            TargetLanguageCode: lang
        });

        const response = await client.send(command);
        return {
            statusCode: 200,
            body: JSON.stringify({ translated: response.TranslatedText })
        };
    } catch (e) {
        return { statusCode: 500, body: JSON.stringify({ error: e.message }) };
    }
};
