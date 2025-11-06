import cv2
import mediapipe as mp
import numpy as np
import tensorflow as tf
import time

# --- Load trained model ---
model = tf.keras.models.load_model('gesture_classifier.h5')

# --- Define your gesture labels ---
# Make sure these match your dataset folder names / training labels
GESTURES = ["A", "B", "HELLO", "ILOVEYOU"]

# --- Initialize MediaPipe Hands ---
mp_hands = mp.solutions.hands
mp_drawing = mp.solutions.drawing_utils

hands = mp_hands.Hands(
    static_image_mode=False,
    max_num_hands=1,
    min_detection_confidence=0.7,
    min_tracking_confidence=0.7,
)

# --- Initialize webcam ---
cap = cv2.VideoCapture(0)
sequence = []
SEQ_LENGTH = 30  # Must match model input shape
last_prediction = ""
cooldown = 0

print("🖐 Starting live prediction... Press 'q' to quit.")

while cap.isOpened():
    ret, frame = cap.read()
    if not ret:
        break

    # Flip horizontally for selfie-view
    frame = cv2.flip(frame, 1)
    h, w, _ = frame.shape

    # Convert BGR to RGB
    rgb_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
    result = hands.process(rgb_frame)

    # Extract landmarks
    if result.multi_hand_landmarks:
        for hand_landmarks in result.multi_hand_landmarks:
            mp_drawing.draw_landmarks(
                frame, hand_landmarks, mp_hands.HAND_CONNECTIONS)

            landmarks = []
            for lm in hand_landmarks.landmark:
                landmarks.extend([lm.x, lm.y, lm.z])

            sequence.append(landmarks)

            # Keep last SEQ_LENGTH frames only
            if len(sequence) > SEQ_LENGTH:
                sequence = sequence[-SEQ_LENGTH:]

            # Predict when we have enough frames
            if len(sequence) == SEQ_LENGTH and cooldown == 0:
                input_data = np.expand_dims(sequence, axis=0)
                prediction = model.predict(input_data, verbose=0)
                pred_index = np.argmax(prediction)
                confidence = prediction[0][pred_index]

                gesture = GESTURES[pred_index]

                if confidence > 0.75:  # Confidence threshold
                    last_prediction = f"{gesture.upper()} ({confidence*100:.1f}%)"
                    cooldown = 15  # Small cooldown to prevent flicker
    else:
        sequence = []

    # Cooldown counter
    if cooldown > 0:
        cooldown -= 1

    # Show prediction text
    cv2.putText(frame, last_prediction, (20, 50),
                cv2.FONT_HERSHEY_SIMPLEX, 1, (0, 255, 0), 3)

    cv2.imshow('Gesture Prediction', frame)

    if cv2.waitKey(1) & 0xFF == ord('q'):
        break

cap.release()
cv2.destroyAllWindows()
