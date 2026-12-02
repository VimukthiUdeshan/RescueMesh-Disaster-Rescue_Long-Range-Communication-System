import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.ensemble import RandomForestClassifier
import joblib

# Load dataset
df = pd.read_csv("data_set/msgs.csv")

# Data cleaning
df = df.dropna()
df = df.drop_duplicates()

# Features and labels
X = df["message"]
y = df["label"]

# Text vectorization
vectorizer = TfidfVectorizer()

X_vectorized = vectorizer.fit_transform(X)

# Train model
model = RandomForestClassifier(n_estimators=100)
model.fit(X_vectorized, y)

# Save model + vectorizer
joblib.dump(model, "model/flood_model.pkl")
joblib.dump(vectorizer, "model/vectorizer.pkl")

print("Training completed!")