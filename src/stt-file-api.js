const { TranscribeClient, StartTranscriptionJobCommand, GetTranscriptionJobCommand } = require("@aws-sdk/client-transcribe");
const { logUsage } = require("./utils/logger");
const transcribe = new TranscribeClient({ region: process.env.AWS_REGION });

function convertHttpToS3Uri(httpUrl) {
    try {
        const url = new URL(httpUrl);
        if (url.hostname.includes(".s3.")) {
            const bucket = url.hostname.split(".s3")[0];
            const key = url.pathname.substring(1);
            return `s3://${bucket}/${key}`;
        }
        // Handle CloudFront for this specific distribution
        // Maps https://dnicugzydez8x.cloudfront.net/key -> s3://TRANSCRIPTS_BUCKET/key
        if (url.hostname === "dnicugzydez8x.cloudfront.net") {
            const bucket = process.env.TRANSCRIPTS_BUCKET;
            const key = url.pathname.substring(1);
            return `s3://${bucket}/${key}`;
        }
        return null;
    } catch (e) { return null; }
}

exports.handler = async (event) => {
    try {
        const { fileUrl, jobId, language, userId, userName } = JSON.parse(event.body || "{}");

        if (!userId) {
            return { statusCode: 400, body: JSON.stringify({ error: "Missing required field: user_id" }) };
        }
        const s3Uri = convertHttpToS3Uri(fileUrl);

        if (!s3Uri) return { statusCode: 400, body: "Invalid S3 URL" };

        const jobName = jobId || `stt-manual-${Date.now()}`;

        await transcribe.send(new StartTranscriptionJobCommand({
            TranscriptionJobName: jobName,
            LanguageCode: language || "en-US",
            Media: { MediaFileUri: s3Uri },
            OutputBucketName: process.env.TRANSCRIPTS_BUCKET,
            OutputKey: `transcripts/${jobName}.json`
        }));

        // Poll for completion
        let jobStatus = "IN_PROGRESS";
        let transcriptUri = null;

        while (jobStatus === "IN_PROGRESS" || jobStatus === "QUEUED") {
            await new Promise(resolve => setTimeout(resolve, 1000)); // Wait 1 sec

            const jobData = await transcribe.send(new GetTranscriptionJobCommand({ TranscriptionJobName: jobName }));
            jobStatus = jobData.TranscriptionJob.TranscriptionJobStatus;

            if (jobStatus === "COMPLETED") {
                transcriptUri = jobData.TranscriptionJob.Transcript.TranscriptFileUri;
            } else if (jobStatus === "FAILED") {
                throw new Error("Transcription Job Failed: " + jobData.TranscriptionJob.FailureReason);
            }
        }

        // Fetch Transcript Result from S3
        const { S3Client, GetObjectCommand } = require("@aws-sdk/client-s3");
        const s3 = new S3Client({ region: process.env.AWS_REGION });

        const transcriptKey = `transcripts/${jobName}.json`;
        const s3Response = await s3.send(new GetObjectCommand({
            Bucket: process.env.TRANSCRIPTS_BUCKET,
            Key: transcriptKey
        }));

        const transcriptJsonStr = await s3Response.Body.transformToString();
        const transcriptJson = JSON.parse(transcriptJsonStr);
        const transcriptText = transcriptJson.results.transcripts[0].transcript;

        const resultPayload = {
            statusCode: 200,
            body: JSON.stringify({
                message: "Job Completed",
                jobName,
                transcript: transcriptText
            })
        };

        // Log Usage
        await logUsage(userId, userName, "stt", { fileUrl, language: language || "en-US", transcriptLength: transcriptText ? transcriptText.length : 0 });

        return resultPayload;
    } catch (e) {
        return { statusCode: 500, body: JSON.stringify({ error: e.message }) };
    }
};
