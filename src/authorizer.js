exports.handler = async (event) => {
    // API Gateway Payload Format 2.0 (HTTP API)
    // Headers are lowercase in 2.0
    const headers = event.headers || {};
    // Check for x-api-key header (case-insensitive)
    const clientKey = headers['x-api-key'] || headers['X-Api-Key'];
    const expectedKey = process.env.CLIENT_API_KEY;

    console.log("Debug - Headers:", JSON.stringify(headers));
    console.log("Debug - Env Key Exists:", !!expectedKey);
    console.log("Debug - Client Key Exists:", !!clientKey);

    let isAuthorized = false;
    if (expectedKey && clientKey === expectedKey) {
        isAuthorized = true;
    } else {
        console.log("Unauthorized access attempt or missing config.");
    }

    // Return IAM Policy (works for both Simple and IAM Authorizers)
    // For HTTP API, returning a policy is standard if simple response is not strictly enforced
    // Simple Response for HTTP API Message Format 2.0
    const response = {
        "isAuthorized": isAuthorized
    };

    return response;
};
