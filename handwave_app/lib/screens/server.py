from flask import Flask, request, jsonify
from flask_cors import CORS
import base64
import cv2
import numpy as np
import mediapipe as mp
from tensorflow.keras.models import load_model
from collections import deque
import logging

app = Flask(__name__)
CORS(app)

# -------------------- Logging --------------------
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s [%(levelname)s] %(message)s',
    datefmt='%H:%M:%S'
)

# -------------------- Model Setup --------------------
MODEL_PATH = "gesture_classifier.h5"
SEQUENCE_LENGTH = 5   # testing faster with fewer frames
MODEL_EXPECTED_LENGTH = 30   # model expects 30 frames
NUM_FEATURES = 63
LABELS = ['A', 'B', 'HELLO', 'ILOVEYOU']

try:
    model = load_model(MODEL_PATH)
    logging.info("✅ Loaded model successfully!")
except Exception as e:
    logging.error(f"❌ Failed to load model: {e}")
    model = None

mp_hands = mp.solutions.hands
hands = mp_hands.Hands(
    static_image_mode=False,
    max_num_hands=1,
    min_detection_confidence=0.5,
    min_tracking_confidence=0.5
)

sequence = deque(maxlen=SEQUENCE_LENGTH)

# -------------------- Extract Landmarks --------------------
def extract_landmarks(frame):
    frame = cv2.flip(frame, 1)  # Mirror for selfie view
    rgb_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
    results = hands.process(rgb_frame)
    if not results.multi_hand_landmarks:
        return None
    landmarks = []
    for lm in results.multi_hand_landmarks[0].landmark:
        landmarks.extend([lm.x, lm.y, lm.z])
    return landmarks if len(landmarks) == NUM_FEATURES else None

# -------------------- Prediction Endpoint --------------------
@app.route("/predict", methods=["POST"])
def predict():
    try:
        if model is None:
            return jsonify({"error": "Model not loaded"}), 500

        data = request.get_json()
        image_b64 = data.get("image")

        if not image_b64:
            return jsonify({"error": "No image provided"}), 400

        # Decode base64 to image
        if ',' in image_b64:
            image_b64 = image_b64.split(',')[1]
        image_bytes = base64.b64decode(image_b64)
        np_arr = np.frombuffer(image_bytes, np.uint8)
        frame = cv2.imdecode(np_arr, cv2.IMREAD_COLOR)

        if frame is None or frame.size == 0:
            return jsonify({"error": "Invalid image frame"}), 400

        # Extract landmarks
        landmarks = extract_landmarks(frame)
        if landmarks is None:
            return jsonify({"prediction": "No hand detected", "confidence": 0.0})

        sequence.append(landmarks)

        # Wait until we have enough frames
        if len(sequence) < SEQUENCE_LENGTH:
            return jsonify({"prediction": "Collecting frames...", "confidence": 0.0})

        # Prepare sequence and pad if needed
        X = np.expand_dims(np.array(sequence), axis=0)
        if X.shape[1] < MODEL_EXPECTED_LENGTH:
            padding = np.zeros((MODEL_EXPECTED_LENGTH - X.shape[1], NUM_FEATURES))
            X = np.concatenate((padding, X[0]), axis=0)
            X = np.expand_dims(X, axis=0)

        prediction = model.predict(X, verbose=0)
        label_index = np.argmax(prediction)
        label = LABELS[label_index]
        confidence = float(np.max(prediction))

        logging.info(f"🖐 Prediction: {label} ({confidence:.2f})")

        return jsonify({"prediction": label, "confidence": confidence})

    except Exception as e:
        logging.error(f"Error in /predict: {e}")
        return jsonify({"error": str(e)}), 500


if __name__ == "__main__":
    logging.info("🚀 HandWave server running at http://0.0.0.0:5000")
    app.run(host="0.0.0.0", port=5000)
