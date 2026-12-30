// worker.js

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Authorization, Content-Type, Accept",
  "Access-Control-Max-Age": "86400",
};

function jsonResponse(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

export default {
  async fetch(req, env) {
    // 1. Handle browser CORS preflight
    if (req.method === "OPTIONS") {
      return new Response(null, {
        status: 204,
        headers: corsHeaders,
      });
    }

    // 2. Allow POST only
    if (req.method !== "POST") {
      return jsonResponse(
        { success: false, error: "POST method required." },
        405
      );
    }

    try {
      console.log("STEP 1: Request received");

      // 3. Check environment variables
      if (!env.FIREBASE_WEB_API_KEY || !env.GEMINI_API_KEY) {
        console.error("Missing required Worker secrets.");
        return jsonResponse(
          { success: false, error: "Server configuration incomplete." },
          500
        );
      }

      // 4. Verify Firebase token
      const authorization = req.headers.get("Authorization") || "";
      const idToken = authorization.startsWith("Bearer ")
        ? authorization.slice(7)
        : "";

      if (!idToken) {
        return jsonResponse(
          { success: false, error: "Authentication token missing." },
          401
        );
      }

      console.log("STEP 2: Checking Firebase token");

      const who = await fetch(
        `https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=${env.FIREBASE_WEB_API_KEY}`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ idToken }),
          signal: AbortSignal.timeout(12000),
        }
      );

      if (!who.ok) {
        console.error("STEP 3: Firebase authentication failed:", who.status);
        return jsonResponse(
          { success: false, error: "Unauthorized. Please login again." },
          401
        );
      }

      console.log("STEP 3: Firebase authentication successful");

      // 5. Read request data
      const body = await req.json();
      const prompt = body.prompt;
      const pdf = body.pdf;

      if (!prompt || typeof prompt !== "string") {
        return jsonResponse(
          { success: false, error: "A valid prompt is required." },
          400
        );
      }

      const parts = [
        { text: prompt.slice(0, 30000) },
      ];

      if (pdf) {
        parts.push({
          inline_data: {
            mime_type: "application/pdf",
            data: pdf,
          },
        });
      }

      // 6. Call Gemini
      const model = env.GEMINI_MODEL || "gemini-3.8-flash";

      console.log("STEP 4: Preparing Gemini request");
      console.log("STEP 5: Calling Gemini model:", model);

      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "x-goog-api-key": env.GEMINI_API_KEY,
          },
          body: JSON.stringify({
            contents: [{ parts }],
          }),
          signal: AbortSignal.timeout(25000),
        }
      );

      console.log("STEP 6: Gemini response status:", response.status);
if (!response.ok) {
  const errorDetails = await response.text();

  console.error("Gemini API error:", errorDetails);

  return jsonResponse(
    {
      success: false,
      error: "Gemini AI request failed.",
      geminiStatus: response.status,
      details: errorDetails.slice(0, 2000),
    },
    502
  );
}

      const data = await response.json();

      const answer = (data.candidates?.[0]?.content?.parts || [])
        .map((part) => part.text || "")
        .join("")
        .trim();

      if (!answer) {
        console.error("Gemini returned an empty response.");

        return jsonResponse(
          { success: false, error: "Gemini returned an empty response." },
          502
        );
      }

      console.log("STEP 7: AI response successful");

      return jsonResponse({
        success: true,
        text: answer,
        model: model,
      });

    } catch (error) {
      console.error("Worker error:", error.message);

      return jsonResponse(
        {
          success: false,
          error: error.name === "TimeoutError"
            ? "Request timed out. Please try again."
            : "AI service temporarily unavailable.",
        },
        500
      );
    }
  },
};