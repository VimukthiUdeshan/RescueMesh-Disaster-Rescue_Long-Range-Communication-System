from flask import Flask, request, jsonify
import joblib

app = Flask(__name__)

# Load trained model and vectorizer
model = joblib.load("model/flood_model.pkl")
vectorizer = joblib.load("model/vectorizer.pkl")

# Prediction endpoint
@app.route("/predict", methods=["POST"])
def predict():
    data = request.json

    if "message" not in data:
        return jsonify({"error": "No message provided"}), 400

    message = data["message"]

    # Transform text
    message_vector = vectorizer.transform([message])

    # Predict severity
    prediction = model.predict(message_vector)[0]

    return jsonify({
        "severity": prediction
    })

if __name__ == "__main__":
    app.run(port=5000, debug=True)