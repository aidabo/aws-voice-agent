const { SchemasClient, CreateSchemaCommand, UpdateSchemaCommand, DescribeSchemaCommand } = require("@aws-sdk/client-schemas");
const fs = require('fs');

const client = new SchemasClient({ region: process.env.AWS_REGION });
const REGISTRY = "lambda-testevent-schemas";

const functionEvents = {
    "ai-llm": [
        { name: "test-expand", file: "events/llm.json" },
        { name: "test-deepseek-v3", file: "events/llm-deepseek-v3.json" },
        { name: "test-deepseek-r1", file: "events/llm-deepseek-r1.json" },
        { name: "test-gemini-pro", file: "events/llm-gemini-pro.json" },
        { name: "test-gemini-flash", file: "events/llm-gemini-flash.json" }
    ],
    "ai-translate": [
        { name: "test-translate", file: "events/translate.json" }
    ],
    "ai-tts": [
        { name: "test-tts", file: "events/tts.json" }
    ],
    "ai-stt-auth": [
        { name: "test-auth", file: "events/stt-auth.json" }
    ],
    "ai-stt-file": [
        { name: "test-file", file: "events/stt-file.json" }
    ],
    "ai-ghost-webhook": [
        { name: "test-webhook", file: "events/ghost-webhook.json" }
    ]
};

async function publishFunctionEvents(funcName, events) {
    const schemaName = `_${funcName}-schema`;
    const examples = {};

    for (const event of events) {
        if (fs.existsSync(event.file)) {
            const eventContent = JSON.parse(fs.readFileSync(event.file, 'utf8'));
            examples[event.name] = { value: eventContent };
        } else {
            console.warn(`Warning: Event file ${event.file} not found.`);
        }
    }

    const content = JSON.stringify({
        openapi: "3.0.0",
        info: {
            version: "1.0.0",
            title: "Event"
        },
        paths: {},
        components: {
            examples: examples
        }
    });

    console.log(`Publishing events for '${funcName}' (${Object.keys(examples).length} events)...`);

    try {
        await client.send(new DescribeSchemaCommand({ RegistryName: REGISTRY, SchemaName: schemaName }));
        await client.send(new UpdateSchemaCommand({
            RegistryName: REGISTRY,
            SchemaName: schemaName,
            Content: content,
            Type: "OpenApi3"
        }));
        console.log(`Updated schema for ${funcName}`);
    } catch (e) {
        if (e.name === 'NotFoundException') {
            await client.send(new CreateSchemaCommand({
                RegistryName: REGISTRY,
                SchemaName: schemaName,
                Content: content,
                Type: "OpenApi3"
            }));
            console.log(`Created schema for ${funcName}`);
        } else if (e.name === 'ConflictException') {
            console.log(`Schema for ${funcName} is already up to date.`);
        } else {
            console.error(`Error publishing for ${funcName}:`, e);
            // Don't exit process, try other functions
        }
    }
}

async function main() {
    for (const [funcName, events] of Object.entries(functionEvents)) {
        await publishFunctionEvents(funcName, events);
    }
    console.log("All events published.");
}

main();
