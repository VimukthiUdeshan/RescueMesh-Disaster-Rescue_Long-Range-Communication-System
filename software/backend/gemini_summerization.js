const axios = require("axios");

async function summarizeMessage(message) {
    try {

        const prompt = `
You are a disaster response assistant.

Summarize the following emergency message into a short 1-2 line rescue summary.

Keep meaning accurate.

If the message is in Sinhala, respond in Sinhala.

Message:
${message}
`;

        const response = await axios.post(
            `https://generativelanguage.googleapis.com/v1/models/gemini-2.0-flash:generateContent?key=${process.env.GEMINI_API_KEY}`,
            {
                contents: [{
                    parts: [{ text: prompt }]
                }]
            }
        );

        return response.data.candidates[0].content.parts[0].text;

    } catch (err) {
        console.error("Gemini Error:", err);
        return message;
    }
}

module.exports = summarizeMessage;