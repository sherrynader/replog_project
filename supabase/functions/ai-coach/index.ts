// The AI Coach. The app sends the chat and a short summary of the user's data.
// This function adds the secret Gemini key, asks Gemini and returns the answer.
// The key is saved in Supabase as GEMINI_API_KEY. Never write it in this file.
import { withSupabase } from "npm:@supabase/server@1";

const GEMINI_URL =
  "https://generativelanguage.googleapis.com/v1beta/models/gemini-helium:generateContent";

// The role and the limits of the coach
const RULES = `You are the fitness coach inside the app MoveMate.
- Only talk about exercise, water, food, sleep, healthy habits and the user's progress.
- If the question is about anything else, politely say that you are a fitness coach.
- Use the user's data below when it helps. Never invent data that is not there.
- If the user mentions pain, an injury or an illness, tell them to see a doctor.
- Answer in simple words, in less than 120 words, as plain text without Markdown.`;

export default {
  // auth: "user" means that only people who logged in to the app get an answer
  fetch: withSupabase({ auth: "user" }, async (request) => {
    try {
      const { messages, summary } = await request.json();

      // Gemini calls the two sides of a chat "user" and "model".
      // Only the last 9 messages are sent, to stay inside the free limit.
      const contents = messages.slice(-9).map((message) => ({
        role: message.is_user ? "user" : "model",
        parts: [{ text: message.text.slice(0, 2000) }],
      }));

      const response = await fetch(GEMINI_URL, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-goog-api-key": Deno.env.get("GEMINI_API_KEY") ?? "",
        },
        body: JSON.stringify({
          systemInstruction: {
            parts: [{ text: `${RULES}\n\nThe user's data:\n${summary.slice(0, 3000)}` }],
          },
          contents,
        }),
      });

      if (!response.ok) {
        // Shown in the function's logs in Supabase, not in the app
        console.error("Gemini failed:", response.status, await response.text());
        // 429 means too many questions. The app shows its own message for it.
        const status = response.status === 429 ? 429 : 502;
        return Response.json({ error: "Gemini failed" }, { status });
      }

      const data = await response.json();
      const parts = data.candidates?.[0]?.content?.parts ?? [];
      const answer = parts.map((part) => part.text ?? "").join("").trim();
      if (answer === "") throw new Error("Gemini sent an empty answer");

      return Response.json({ answer });
    } catch (error) {
      console.error("The coach failed:", error);
      return Response.json({ error: "The coach failed" }, { status: 500 });
    }
  }),
};
