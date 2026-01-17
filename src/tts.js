const { PollyClient, SynthesizeSpeechCommand } = require("@aws-sdk/client-polly");
const { logUsage } = require("./utils/logger");
const { S3Client, PutObjectCommand } = require("@aws-sdk/client-s3");

const polly = new PollyClient({ region: process.env.AWS_REGION });
const s3 = new S3Client({ region: process.env.AWS_REGION });

exports.handler = async (event) => {
    try {
        const { text, voiceId, userId, userName } = JSON.parse(event.body || "{}");

        if (!userId) {
            return { statusCode: 400, body: JSON.stringify({ error: "Missing required field: user_id" }) };
        }
        const bucket = process.env.AUDIO_BUCKET;
        const key = `audio/${Date.now()}.mp3`;

        const { AudioStream } = await polly.send(new SynthesizeSpeechCommand({
            Text: text,
            OutputFormat: "mp3",
            VoiceId: voiceId || "Joanna",
            Engine: "neural"
        }));

        // Convert stream to buffer
        const chunks = [];
        for await (const chunk of AudioStream) chunks.push(chunk);
        const buffer = Buffer.concat(chunks);

        await s3.send(new PutObjectCommand({
            Bucket: bucket,
            Key: key,
            Body: buffer,
            ContentType: "audio/mpeg"
        }));

        const audioUrl = `https://${bucket}.s3.amazonaws.com/${key}`;

        // Log Usage
        await logUsage(userId, userName, "tts", { voice: voiceId || "Joanna", charCount: text ? text.length : 0, audioUrl });

        return {
            statusCode: 200,
            body: JSON.stringify({ url: audioUrl })
        };
    } catch (e) {
        return { statusCode: 500, body: JSON.stringify({ error: e.message }) };
    }
};
