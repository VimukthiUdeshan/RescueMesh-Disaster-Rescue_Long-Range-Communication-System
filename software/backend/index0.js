const express = require("express");
const cors = require("cors");
const admin = require("firebase-admin");
const axios = require("axios");

const app = express();
app.use(cors());
app.use(express.json());

const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();
const { Timestamp } = admin.firestore;

app.get("/", (req, res) => {
  res.send("✅ SOS API is running");
});

app.post("/api/sos", async (req, res) => {
  try {
    let data;

    if (req.body.raw) {
      const parts = req.body.raw.split("|");

      if (
        parts.length !== 5 ||
        isNaN(parts[2]) ||
        isNaN(parts[3]) ||
        isNaN(parts[4])
      ) {
        return res.status(400).json({
          success: false,
          message: "Invalid raw string format"
        });
      }

      data = {
        deviceId: parts[0],
        message: parts[1],
        latitude: Number(parts[2]),
        longitude: Number(parts[3]),
        members: Number(parts[4]),
        status: "Active",
        handled: false,
        actionTaken: "Not Assigned",
        timestamp: Timestamp.now()
      };
    } else {
      const { deviceId, message, latitude, longitude, members } = req.body;

      if (!deviceId || !message || latitude == null || longitude == null || members == null) {
        return res.status(400).json({
          success: false,
          message: "Missing required fields"
        });
      }

      data = {
        deviceId,
        message,
        latitude: Number(latitude),
        longitude: Number(longitude),
        members: Number(members),
        status: "Active",
        handled: false,
        actionTaken: "Not Assigned",
        timestamp: Timestamp.now()
      };
    }

    // --- Call AI for Severity Prediction ---
    try {
      const aiResponse = await axios.post(
        "http://127.0.0.1:5000/predict",
        { message: data.message }
      );

      data.severity = aiResponse.data.severity; // add severity field

    } catch (err) {
      console.error("AI Prediction Error:", err.message);
      data.severity = "Unknown"; // fallback if AI fails
    }

    // --- Save to Firebase Firestore ---
    await db.collection("C1").add(data);

    res.status(200).json({
      success: true,
      message: "SOS received successfully"
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({
      success: false,
      message: "Server error"
    });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`🚀 Server running on ${PORT}`));
