require("dotenv").config();
const express = require("express");
const cors = require("cors");
const admin = require("firebase-admin");
const axios = require("axios");
const summarizeMessage = require("./gem");

const app = express();
app.use(cors());
app.use(express.json());

const serviceAccount = require("./serviceAccountKey.json");
admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });

const db = admin.firestore();
const { Timestamp } = admin.firestore;

/**
 * BACKGROUND WORKER
 * Processes AI updates without blocking the initial SOS response.
 */
async function processEmergencyAI(docId, message) {
  let severity = "Unknown";
  let summary = message;

  try {
    // Clean message for AI (Remove special chars but keep Sinhala)
    const cleaned = message.replace(/[^a-zA-Z\u0D80-\u0DFF\s]/g, "").trim();

    if (cleaned.toUpperCase() === "SOS") {
      severity = "High";
      summary = "Emergency SOS alert received";
    } else {
      // 1. Local Prediction (Severity)
      try {
        const aiResponse = await axios.post("http://127.0.0.1:5000/predict", { message: cleaned });
        severity = aiResponse.data.severity || "Unknown";
      } catch (e) { console.error("Local Model Error:", e.message); }

      // 2. Gemini Summary
      if (cleaned.length > 40) {
        try {
          summary = await summarizeMessage(cleaned);
        } catch (e) { console.error("Gemini failed after retries."); }
      }
    }

    // Update the record in Firestore
    await db.collection("C1").doc(docId).update({
      severity: severity,
      summary: summary,
      aiProcessedAt: Timestamp.now()
    });

    console.log(`✅ AI processing complete for: ${docId}`);
  } catch (error) {
    console.error("Background Worker Failure:", error);
  }
}

/**
 * MAIN SOS ENDPOINT
 */
app.post("/api/sos", async (req, res) => {
  try {
    let message, data;

    // Standardize input from raw string or JSON
    if (req.body.raw) {
      const p = req.body.raw.split("|");
      if (p.length !== 5) return res.status(400).json({ success: false, message: "Invalid format" });
      message = p[1];
      data = { deviceId: p[0], message, latitude: Number(p[2]), longitude: Number(p[3]), members: Number(p[4]) };
    } else {
      const { deviceId, message: msg, latitude, longitude, members } = req.body;
      message = msg;
      data = { deviceId, message, latitude, longitude, members };
    }

    // Add metadata for tracking
    const sosPayload = {
      ...data,
      status: "Active",
      handled: false,
      severity: "Processing...", 
      summary: "Analyzing message...",
      timestamp: Timestamp.now()
    };

    // 1. SAVE TO FIRESTORE IMMEDIATELY
    const docRef = await db.collection("C1").add(sosPayload);

    // 2. RESPOND TO SENDER IMMEDIATELY
    res.status(200).json({
      success: true,
      message: "Emergency logged. Support is being dispatched.",
      sosId: docRef.id
    });

    // 3. START AI IN BACKGROUND (DO NOT AWAIT)
    processEmergencyAI(docRef.id, message).catch(err => console.error(err));

  } catch (err) {
    console.error("API Error:", err);
    res.status(500).json({ success: false, message: "Server error" });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`🚀 Rescue API online on port ${PORT}`));