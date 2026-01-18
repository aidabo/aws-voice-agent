
const https = require('https');

const API_URL = "https://api.60-think.com/llm";
// From .env.production
const CLIENT_API_KEY = "303921858274331bc15b2ed381992766";

const providers = [
    { name: 'deepseek', model: 'deepseek-chat' },
    { name: 'glm', model: 'GLM-4' },
    //{ name: 'qwen', model: 'qwen-turbo' },
    //{ name: 'minimax', model: 'abab5.5-chat' },
    { name: 'gemini', model: 'gemini-2.5-flash' }, // Updated from gemini-pro
    { name: 'gemini', model: 'gemini-3-pro-preview' } // Keep old to verify fail/success
];

async function postRequest(data) {
    return new Promise((resolve, reject) => {
        const payload = JSON.stringify(data);
        const options = {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'x-api-key': CLIENT_API_KEY
            }
        };

        const req = https.request(API_URL, options, (res) => {
            let body = '';
            res.on('data', (chunk) => body += chunk);
            res.on('end', () => {
                try {
                    const json = JSON.parse(body);
                    resolve({ statusCode: res.statusCode, body: json });
                } catch (e) {
                    resolve({ statusCode: res.statusCode, body: body });
                }
            });
        });

        req.on('error', (e) => reject(e));
        req.write(payload);
        req.end();
    });
}

async function runTests() {
    console.log(`Running Remote Tests against ${API_URL}`);
    console.log(`Key: ${CLIENT_API_KEY.substring(0, 6)}...`);

    for (const p of providers) {
        console.log(`\nTesting ${p.name} / ${p.model}...`);
        const event = {
            provider: p.name,
            model: p.model,
            prompt: "Say 'Hello from Remote Lambda' in one word.",
            userId: "remote-tester",
            userName: "Remote Tester"
        };

        try {
            const result = await postRequest(event);
            if (result.statusCode === 200) {
                console.log(`[PASS] ${p.name}/${p.model}`);
                console.log(`Response: ${JSON.stringify(result.body)}`);
            } else {
                console.log(`[FAIL] ${p.name}/${p.model} - Status: ${result.statusCode}`);
                console.log(`Error: ${JSON.stringify(result.body)}`);
            }
        } catch (e) {
            console.log(`[FAIL] ${p.name}/${p.model} - Exception: ${e.message}`);
        }
    }
}

runTests();
