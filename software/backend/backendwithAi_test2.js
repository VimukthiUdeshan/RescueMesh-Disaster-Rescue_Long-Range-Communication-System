require("dotenv").config();
const express = require("express");
const cors = require("cors");
const admin = require("firebase-admin");
const axios = require("axios");
// const summarizeMessage = require("./openai");
// const summarizeMessage = require("./gemini_summerization");
const summarizeMessage = require("./gem");

const app = express();
app.use(cors());
app.use(express.json());

const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();
const { Timestamp } = admin.firestore;

/* ================= HELPERS ================= */

function makeMessageId(node_key, seq) {
  const safeSeq = String(seq).trim().padStart(2, "0");
  return `${String(node_key).trim()}_${safeSeq}`;
}

async function isRecentDuplicate(node_key, seq, flag, message) {
  const snapshot = await db
    .collection("C1")
    .where("node_key", "==", node_key)
    .where("seq", "==", seq)
    .where("flag", "==", flag)
    .where("message", "==", message)
    .get();

  const now = Date.now();

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const ts = data.timestamp?.toDate?.()?.getTime?.() || 0;

    // Duplicate only if within the last 60 seconds
    if (now - ts < 60000) {
      return true;
    }
  }

  return false;
}

function sanitizeReplyText(text) {
  return String(text || "")
    .replace(/[^\x20-\x7E]/g, " ")
    .replace(/\s+/g, " ")
    .trim()
    .slice(0, 200);
}

function cleanIncomingText(text) {
  const original = String(text || "").trim();
  const cleaned = original.replace(/[^a-zA-Z\u0D80-\u0DFF\s]/g, "").trim();
  return cleaned || original;
}

/* ================= ROUTES ================= */

app.get("/", (req, res) => {
  res.send("✅ SOS API is running");
});

app.post("/api/sos", async (req, res) => {
  try {
    let { node_key, seq, flag, decrypted } = req.body;

    if (
      node_key == null ||
      seq == null ||
      flag == null ||
      decrypted == null
    ) {
      return res.status(400).json({
        success: false,
        message: "Missing required fields",
      });
    }

    node_key = String(node_key).trim();
    seq = String(seq).trim();
    flag = String(flag).trim();
    const message = String(decrypted).trim();

    if (!node_key || !seq || !flag || !message) {
      return res.status(400).json({
        success: false,
        message: "Invalid or empty required fields",
      });
    }

    const messageId = makeMessageId(node_key, seq);

    const deviceRef = db.collection("registered_devices").doc(node_key);
    const deviceSnap = await deviceRef.get();

    if (!deviceSnap.exists) {
      return res.status(403).json({
        success: false,
        message: "Unauthorized device key",
      });
    }

    const deviceData = deviceSnap.data();

    if (!deviceData?.isActive) {
      return res.status(403).json({
        success: false,
        message: "Device is inactive",
      });
    }

    // Duplicate detection
    const duplicate = await isRecentDuplicate(node_key, seq, flag, message);
    if (duplicate) {
      return res.status(200).json({
        success: true,
        duplicate: true,
        message: "Duplicate message ignored",
        messageId,
      });
    }

    const data = {
      messageId,
      node_key,
      seq,
      flag,
      rawMessage: null,
      message,
      ownerName: deviceData.ownerName || "",
      mobileNumber: deviceData.mobileNumber || "",
      familyMembers: Number(deviceData.familyMembers || 0),
      latitude: Number(deviceData.homeLatitude ?? 0),
      longitude: Number(deviceData.homeLongitude ?? 0),
      status: "Active",
      handled: false,
      actionTaken: "Not Assigned",
      timestamp: Timestamp.now(),
    };

    // Severity + summary
    if (flag === "BTN_CRITICAL") {
      data.severity = "Critical";
      data.summary = "Critical emergency SOS alert received";
    } else if (flag === "BTN_GENERAL") {
      data.severity = "Moderate";
      data.summary = "General safety issue reported";
    } else {
      const cleanMessage = cleanIncomingText(message);

      try {
        const aiResponse = await axios.post(
          "http://127.0.0.1:5000/predict",
          { message: cleanMessage }
        );

        data.severity = aiResponse.data?.severity || "Unknown";

        if (cleanMessage.length > 40) {
          try {
            data.summary = await summarizeMessage(cleanMessage);
          } catch (err) {
            console.error("Summary AI Error:", err.message);
            data.summary = cleanMessage;
          }
        } else {
          data.summary = cleanMessage;
        }
      } catch (err) {
        console.error("AI Prediction Error:", err.message);
        data.severity = "Unknown";
        data.summary = cleanMessage;
      }
    }

    await db.collection("C1").add(data);

    return res.status(200).json({
      success: true,
      duplicate: false,
      message: "SOS received successfully",
      severity: data.severity,
      messageId,
    });
  } catch (err) {
    console.error("SOS route error:", err);
    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
});

app.post("/api/reply", async (req, res) => {
  try {
    let { messageId, replyText, sentBy } = req.body;

    if (messageId == null || replyText == null) {
      return res.status(400).json({
        success: false,
        message: "messageId and replyText are required",
      });
    }

    messageId = String(messageId).trim();
    sentBy = String(sentBy || "Dashboard Operator").trim();

    if (!messageId) {
      return res.status(400).json({
        success: false,
        message: "messageId cannot be empty",
      });
    }

    const cleanReply = sanitizeReplyText(replyText);

    if (!cleanReply) {
      return res.status(400).json({
        success: false,
        message: "Reply text is empty after sanitization",
      });
    }

    const sosSnapshot = await db
      .collection("C1")
      .where("messageId", "==", messageId)
      .limit(1)
      .get();

    if (sosSnapshot.empty) {
      return res.status(404).json({
        success: false,
        message: "Original SOS message not found",
      });
    }

    const sosDoc = sosSnapshot.docs[0];
    const sosData = sosDoc.data();

    // Save reply history
    const replyRecord = {
      sosDocId: sosDoc.id,
      messageId,
      targetNodeKey: sosData.node_key,
      seq: sosData.seq,
      replyText: cleanReply,
      sentBy: sentBy || "Dashboard Operator",
      status: "Pending",
      delivered: false,
      timestamp: Timestamp.now(),
    };

    const replyRef = await db.collection("responses").add(replyRecord);

    // Gateway command format expected by gateway:
    // FGR|NODE_KEY|MSG_ID|MESSAGE
    const gatewayCommand = `FGR|${sosData.node_key}|${messageId}|${cleanReply}`;

    // Save command for later gateway/serial handoff
    await db.collection("gateway_outbox").add({
      sosDocId: sosDoc.id,
      messageId,
      targetNodeKey: sosData.node_key,
      command: gatewayCommand,
      status: "Pending",
      createdAt: Timestamp.now(),
      responseRefId: replyRef.id,
    });

    await sosDoc.ref.update({
      handled: true,
      actionTaken: "Reply sent",
    });

    return res.status(200).json({
      success: true,
      message: "Reply queued successfully",
      gatewayCommand,
      replyId: replyRef.id,
    });
  } catch (err) {
    console.error("Reply route error:", err);
    return res.status(500).json({
      success: false,
      message: "Server error while creating reply",
    });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`🚀 Server running on ${PORT}`));