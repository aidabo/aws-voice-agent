const { GoogleGenerativeAI } = require("@google/generative-ai");

if (!process.env.GEMINI_API_KEY) {
    console.error("GEMINI_API_KEY not set");
    process.exit(1);
}

const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);

async function listModels() {
    try {
        const model = genAI.getGenerativeModel({ model: "gemini-1.5-flash" }); // Placeholder
        // The SDK doesn't expose listModels directly easily in some versions, 
        // but let's try a simple generation to prompt the error which lists models or just try known ones.
        // Actually, let's try to generate with gemini-2.0-flash-exp if available or just 1.5-flash-latest

        console.log("Testing gemini-1.5-flash...");
        try {
            const result = await genAI.getGenerativeModel({ model: "gemini-1.5-flash" }).generateContent("Hello");
            console.log("Success with gemini-1.5-flash");
        } catch (e) { console.log("Failed gemini-1.5-flash: " + e.message); }

        console.log("Testing gemini-pro...");
        try {
            const result = await genAI.getGenerativeModel({ model: "gemini-pro" }).generateContent("Hello");
            console.log("Success with gemini-pro");
        } catch (e) { console.log("Failed gemini-pro: " + e.message); }

    } catch (e) {
        console.error(e);
    }
}

listModels();
