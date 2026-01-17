const { STSClient, AssumeRoleCommand } = require("@aws-sdk/client-sts");
const client = new STSClient({ region: process.env.AWS_REGION });

exports.handler = async (event) => {
    try {
        const { userId } = JSON.parse(event.body || "{}");
        if (!userId) {
            return { statusCode: 400, body: JSON.stringify({ error: "Missing required field: user_id" }) };
        }

        const command = new AssumeRoleCommand({
            RoleArn: process.env.STREAMING_ROLE_ARN,
            RoleSessionName: `GhostUser_${userId}`,
            DurationSeconds: 900
        });
        const data = await client.send(command);

        return {
            statusCode: 200,
            body: JSON.stringify({
                accessKeyId: data.Credentials.AccessKeyId,
                secretAccessKey: data.Credentials.SecretAccessKey,
                sessionToken: data.Credentials.SessionToken,
                region: process.env.AWS_REGION
            })
        };
    } catch (e) {
        return { statusCode: 500, body: JSON.stringify({ error: e.message }) };
    }
};
