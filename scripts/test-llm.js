require('dotenv').config({ path: '.env.production' });
const { handler } = require('../src/llm');

const testCases = [
    {
        name: 'DeepSeek V3',
        event: {
            body: JSON.stringify({
                provider: 'deepseek',
                model: 'deepseek-chat',
                task: 'expand',
                prompt: 'Explain quantum computing simply',
            })
        }
    },
    {
        name: 'Gemini 3 Pro',
        event: {
            body: JSON.stringify({
                provider: 'gemini',
                model: 'gemini-3-pro-preview',
                task: 'expand',
                prompt: 'Explain gravity',
            })
        }
    },
    {
        name: 'Gemini 2.5 Flash',
        event: {
            body: JSON.stringify({
                provider: 'gemini',
                model: 'gemini-2.5-flash',
                task: 'expand',
                prompt: 'List 3 fruits',
            })
        }
    },
    {
        name: 'Gemini Nano Banana',
        event: {
            body: JSON.stringify({
                provider: 'gemini',
                model: 'gemini-2.5-flash-image',
                task: 'expand',
                prompt: 'Describe a banana',
            })
        }
    },
    {
        name: 'Veo 3',
        event: {
            body: JSON.stringify({
                provider: 'gemini',
                model: 'veo-3.0-generate-001',
                task: 'expand',
                prompt: 'A cinematic shot of a futuristic city',
            })
        }
    }
];

async function runTests() {
    console.log('Starting LLM Lambda Tests...\n');

    for (const test of testCases) {
        console.log(`--- Testing ${test.name} ---`);
        try {
            const start = Date.now();
            const result = await handler(test.event);
            const duration = Date.now() - start;

            console.log(`Status: ${result.statusCode}`);
            if (result.statusCode === 200) {
                const body = JSON.parse(result.body);
                console.log(`Model Used: ${body.model}`);
                console.log(`Result Preview: ${body.result ? body.result.substring(0, 100) + '...' : 'No result'}`);
                console.log(`Duration: ${duration}ms`);
                console.log('✅ PASS');
            } else {
                console.log(`Error Body:`, result.body);
                console.log('❌ FAIL');
            }
        } catch (error) {
            console.error('❌ EXCEPTION:', error.message);
        }
        console.log('\n');
    }
}

runTests();
