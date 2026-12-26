<div align="center">

# 🌊 RescueMesh

### Disaster Rescue Long-Range Communication System

*SOS messaging over LoRa for when floods take the mobile network down*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![Status](https://img.shields.io/badge/status-research%20prototype-orange)
![ESP32](https://img.shields.io/badge/ESP32-Arduino-E7352C?logo=espressif&logoColor=white)
![LoRa](https://img.shields.io/badge/LoRa-433%20MHz-6f42c1)
![Node.js](https://img.shields.io/badge/Node.js-Express-339933?logo=nodedotjs&logoColor=white)
![Python](https://img.shields.io/badge/Python-Flask-3776AB?logo=python&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-Android-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Firestore-FFCA28?logo=firebase&logoColor=black)

[Overview](#-overview) • [Architecture](#-architecture) • [Hardware](#-hardware) • [Quick start](#-quick-start) • [Protocol](#-mesh-protocol) • [API](#-api) • [Limitations](#-known-limitations)

</div>

---

## 🔎 Overview

During a flood, people may be stranded with no way to call for help. RescueMesh lets them send an alert from a small ESP32 node. Nearby nodes pass it along over LoRa, and rescue operators see it on a web dashboard with a severity rating.

## ✨ Features

| | Feature | What it does |
|---|---|---|
| 🔴 | **Two-button SOS** | One press sends a general or critical alert |
| 📡 | **Multi-hop relay** | TTL of 5, duplicate filtering and a random 1–5 s delay |
| 📱 | **Phone messaging** | Send text to a node over Bluetooth |
| 🧠 | **Severity rating** | `Critical`, `High`, `Moderate` or `Low` from a text classifier |
| 📝 | **Summaries and reply drafts** | Gemini shortens long messages and suggests replies |
| 🗺️ | **Operator dashboard** | Map, tables, reply centre and chat history |
| 🔑 | **Device registration** | The backend accepts only registered, active node keys |
| 🔋 | **Battery backup** | Charging and load sharing with a 5 V output |

## 🏗 Architecture

```mermaid
flowchart LR
    A["📱 Phone app"] -- Bluetooth --> B["📟 ESP32 node"]
    B -- LoRa --> C["📡 Relay nodes"]
    C -- LoRa --> D["🛰️ Gateway (not in repo)"]
    D -- HTTP --> E["⚙️ Express API"]
    E <--> F["🧠 Flask classifier"]
    E <--> G["✨ Gemini"]
    E <--> H[("🔥 Firestore")]
    H <--> I["🖥️ Web dashboard"]
    I -- replies --> E
```

> [!IMPORTANT]
> The gateway firmware that connects the mesh to the API is **not yet in this repository**. The current upload test only forwards raw text to a test webhook.

### How an alert is handled

```mermaid
flowchart TD
    A["Message reaches the API"] --> B{"Registered and active key?"}
    B -- No --> X["Rejected (403)"]
    B -- Yes --> C{"Same message within 60 s?"}
    C -- Yes --> Y["Ignored as duplicate"]
    C -- No --> D{"Flag?"}
    D -- BTN_CRITICAL --> E["Critical"]
    D -- BTN_GENERAL --> F["Moderate"]
    D -- Other --> G["AI classifier"]
    E --> H["Saved to Firestore"]
    F --> H
    G --> H
```

## 🔧 Hardware

| Part | Role |
|---|---|
| ESP32 NodeMCU (ESP-WROOM-32) | Controller and classic Bluetooth |
| AS32-TTL-100 | 433 MHz LoRa radio |
| 2 push buttons, 2 LEDs | Alerts and status |
| TP4056, DMP1045U, SB220, MT3608 | Charging, load sharing and 5 V boost |
| LiPo 3.7 V | Backup power |
| 3D printed case | [Enclosure files](hardware/hardware/Enclosure/) |

<details>
<summary><b>📌 Pin connections</b></summary>

| Signal | ESP32 GPIO |
|---|---|
| AS32 RXD | 17 |
| AS32 TXD | 16 |
| AS32 MD0 | 25 |
| AS32 MD1 | 26 |
| General button | 33 |
| Critical button | 32 |
| Status LED | 2 |
| Reply LED | 4 |

</details>

<details>
<summary><b>📻 Radio settings</b></summary>

All modules must match.

| Setting | Value |
|---|---|
| `ADDH` / `ADDL` | `0x00` / `0x00` |
| `SPEED` | `0x1A` (9600 bps UART, 2.4 kbps air) |
| `CHAN` | `0x17` (433 MHz) |
| `OPTION` | `0x58` (1000 ms wake time) |

</details>

Power circuit details are in the [power path folder](<hardware/hardware/Power Path Management Circuit/>).

## 🚀 Quick start

```bash
git clone https://github.com/HiranGeeth/RescueMesh-Disaster-Rescue_Long-Range-Communication-System.git
cd RescueMesh-Disaster-Rescue_Long-Range-Communication-System
```

### 1. Node firmware
Upload `hardware/test_codes/Code_1.5_Production_Firmware/FullCode_Encryption_SharedKey` with the Arduino IDE. Open the serial monitor at **115200** baud and enter one of the listed node keys on first boot.

### 2. AI model
```bash
cd software/ai_model
pip install -r requirements.txt
python app.py
```

### 3. Backend (new terminal, from the project root)
```bash
cd software/backend
npm install
cp .env.example .env      # add your Gemini API key
# add your Firebase serviceAccountKey.json to this folder
npm start
```

### 4. Dashboard (new terminal, from the project root)
```bash
cd software/web
python -m http.server 8080
```
Open `http://localhost:8080/admin_dashboard/`.

### 5. Mobile app (Android)
```bash
cd software/mobile_app
flutter pub get
flutter run
```

## 💡 Using a node

| Action | Result |
|---|---|
| Press general button | Sends a general safety alert |
| Press critical button | Sends a critical SOS |
| Type in Bluetooth or serial | Sends your text |
| Type `STATUS` in serial | Shows node details |
| Status LED solid | Ready |
| Both LEDs flash | Reply received |

## 📦 Mesh protocol

```text
FG  | origin | seq | ttl | path | flag | lat | lon | payload
FGR | destination | messageId | payload
LOC | destination | lat | lon
```

Spaces are added here for readability.

## 🔌 API

| Method | Endpoint | Purpose |
|---|---|---|
| `POST` | `/api/sos` or `/api/alerts` | Receive an alert |
| `POST` | `/api/reply-suggestion` | Draft a reply |
| `POST` | `/api/reply` | Queue a reply |
| `GET` | `/api/replies/pending` | Gateway fetches replies |
| `POST` | `/api/replies/mark-sent` | Confirm delivery to mesh |
| `GET` | `/api/replies/history` | Last 50 replies |

## 🧠 AI model

TF-IDF features with a Random Forest classifier, trained on English, Sinhala and romanised Sinhala messages. The dataset has 1000 rows (825 after removing duplicates). No held-out accuracy has been measured yet.

## 📁 Project structure

```text
├── hardware/
│   ├── test_codes/            # ESP32 firmware
│   ├── matlab_simulations/    # Coverage and routing studies
│   └── hardware/              # Enclosure and power circuit
└── software/
    ├── ai_model/              # Severity classifier
    ├── backend/               # Express API
    ├── web/                   # Dashboard, portal, website
    └── mobile_app/            # Flutter app
```

## ⚠ Known limitations

| Area | Limitation |
|---|---|
| 🔓 Security | No real encryption: the firmware uses a fixed character substitution |
| 🔓 Security | The API has no authentication, and node keys are sent in clear text |
| 🔤 Text | Sinhala and unsupported characters become `?` over LoRa; letters arrive in upper case |
| 🔁 Mesh | `FGR` and `LOC` packets can rebroadcast endlessly |
| 🚩 Mesh | Relaying replaces the button flag with `RELAY` |
| 💬 Replies | The node expects encoded replies, but the backend queues plain text |
| 📍 Location | The backend uses the registered home location; app SOS sends no GPS |
| 🔋 Power | Current node firmware has no sleep mode |
| 📏 Range | No field test results are documented |

## 🛣 Roadmap

- [ ] Add gateway firmware
- [ ] Stop reply and location broadcast loops
- [ ] Keep the alert flag when relaying
- [ ] Replace substitution with authenticated encryption
- [ ] Support Sinhala over LoRa
- [ ] Add API authentication
- [ ] Add sleep mode and record range and battery tests

## 🤝 Contributing

Fork the repository, create a branch, and open a pull request. Never commit passwords, `.env` files or service account keys.

## 📄 License

[MIT](LICENSE) © 2025 Hiran Geeth

<div align="center">

**Team RescueMesh**

⭐ Star the repository if you find it useful

</div>
