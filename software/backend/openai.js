require("dotenv").config();
const OpenAI = require("openai");

const openai = new OpenAI({
    apiKey: process.env.GEMINI_API_KEY
});

async function summarizeMessage(message){

    try{

        const response = await openai.chat.completions.create({
            model: "gpt-3.5-turbo",
            messages:[
                {
                    role:"user",
                    content:`
You are a disaster response assistant.

Summarize this emergency flood message into 1-2 lines.

Message:
${message}
`
                }
            ]
        });

        return response.choices[0].message.content;

    }catch(err){
        console.error(err.message);
        return message;
    }
}

module.exports = summarizeMessage;