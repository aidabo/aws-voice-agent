const jwt = require("jsonwebtoken");

function generateGhostToken() {
    if (!process.env.GHOST_ADMIN_API_KEY) {
        console.warn("GHOST_ADMIN_API_KEY is not defined.");
        return null;
    }
    const [id, secret] = process.env.GHOST_ADMIN_API_KEY.split(":");
    if (!id || !secret) {
        console.warn("Invalid GHOST_ADMIN_API_KEY format (expected id:secret).");
        return null;
    }

    return jwt.sign({}, Buffer.from(secret, "hex"), {
        keyid: id,
        algorithm: "HS256",
        expiresIn: "5m",
        audience: "/admin/"
    });
}

async function logUsage(userId, userName, functionName, metadata = {}) {
    const ghostApi = process.env.GHOST_USAGE_API_URL;

    // Log to CloudWatch regardless of API URL presence
    // Keep internal log simple/readable or match new format? 
    // Let's keep internal log informative but constructing the specific payload for Ghost.

    // Ghost API calls usually expect wrapped resources
    const ghostPayload = {
        socialuserlogs: [
            {
                user_id: userId,
                function_used: functionName,
                metadata: JSON.stringify(metadata) // Metadata as string per example
                //created_at: new Date().toISOString() // Ghost standard timestamp field often (optional but good practice)
            }
        ]
    };

    // CloudWatch Log
    console.log("USAGE_LOG:", JSON.stringify(ghostPayload));

    if (!ghostApi) {
        console.warn("Skipping usage log to Ghost CMS: GHOST_USAGE_API_URL not set.");
        return;
    }

    const token = generateGhostToken();
    if (!token) {
        console.error("Failed to generate Ghost Token. usage log not sent.");
        return;
    }

    try {
        const response = await fetch(ghostApi, {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
                "Authorization": `Ghost ${token}`
            },
            body: JSON.stringify(ghostPayload)
        });

        // Response handling...
        if (!response.ok) {
            console.error(`Failed to log usage to Ghost: ${response.status} ${response.statusText}`);
        }
    } catch (e) {
        console.error("Error logging usage to Ghost:", e);
    }
}

module.exports = { logUsage };
