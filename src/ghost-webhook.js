const { PollyClient, SynthesizeSpeechCommand } = require("@aws-sdk/client-polly");
const { S3Client, PutObjectCommand } = require("@aws-sdk/client-s3");
const polly = new PollyClient({ region: process.env.AWS_REGION });
const s3 = new S3Client({ region: process.env.AWS_REGION });

const stripHtml = (html) => html.replace(/<[^>]*>?/gm, '');

exports.handler = async (event) => {
    try {
        console.log("Ghost Webhook Triggered");
        const body = JSON.parse(event.body || "{}");
        const post = body.post?.current;

        if (!post || !post.html) return { statusCode: 200, body: "No content" };

        const text = stripHtml(post.html).substring(0, 2999);
        const key = `audio/${post.slug}.mp3`;

        const { AudioStream } = await polly.send(new SynthesizeSpeechCommand({
            Text: text, OutputFormat: "mp3", VoiceId: "Matthew", Engine: "neural"
        }));

        const chunks = [];
        for await (const chunk of AudioStream) chunks.push(chunk);

        await s3.send(new PutObjectCommand({
            Bucket: process.env.AUDIO_BUCKET, Key: key, Body: Buffer.concat(chunks), ContentType: "audio/mpeg"
        }));

        return { statusCode: 200, body: "Audio Generated" };
    } catch (e) {
        console.error(e);
        return { statusCode: 200, body: JSON.stringify({ error: e.message }) };
    }
};
