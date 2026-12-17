import pandas as pd
import joblib

# Load trained model
model = joblib.load("model.joblib")

# Sample sensor readings
sample_data = pd.DataFrame([{
    "heart_rate": 85,
    "spo2": 98,
    "movement": 0.81,
    "vibration": 0.31,
    "air_quality": 142
}])

# Predict status
prediction = model.predict(sample_data)

print("PawSense AI Prediction:", prediction[0])
print("Note: This is only a demo prediction.")