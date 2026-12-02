const { GoogleGenerativeAI } = require("@google/generative-ai");

const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);

async function summarizeMessage(message) {
  try {
    const model = genAI.getGenerativeModel({
      model: "gemini-1.5-flash"
    });

    const prompt = `
You are a disaster response assistant.

Summarize the following emergency message into 1-2 short lines.
If message is Sinhala, respond in Sinhala.

Message:
${message}
`;

    const result = await model.generateContent(prompt);
    const response = await result.response;
    return response.text();

  } catch (err) {
    console.error("Gemini Error:", err);
    return message;
  }
}

module.exports = summarizeMessage;