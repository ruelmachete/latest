import cv2
import mediapipe as mp
import numpy as np
import os
import time

# -------- CONFIGURATION --------
# ✅ Define your gestures and whether they are static or dynamic
gestures = {
    'A': 'static',
    'B': 'static',
    'HELLO': 'dynamic',
    'ILOVEYOU': 'static'
}

sequence_length = 30  # frames per sequence
samples_per_gesture = 100  # sequences per gesture
data_path = 'data'  # folder to save .npy files
os.makedirs(data_path, exist_ok=True)

# -------- MEDIA PIPE SETUP --------
mp_hands = mp.solutions.hands
hands = mp_hands.Hands(
    static_image_mode=False,
    max_num_hands=1,
    min_detection_confidence=0.5
)
mp_drawing = mp.solutions.drawing_utils

# -------- HELPER FUNCTION --------
def extract_landmarks(image):
    image_rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
    results = hands.process(image_rgb)
    if results.multi_hand_landmarks:
        hand_landmarks = results.multi_hand_landmarks[0]
        return np.array([[lm.x, lm.y, lm.z] for lm in hand_landmarks.landmark]).flatten()
    else:
        return None

# -------- MAIN LOOP --------
cap = cv2.VideoCapture(0)

for gesture, gtype in gestures.items():
    print(f"\n==============================")
    print(f"Get ready to record gesture: '{gesture.upper()}' ({gtype})")
    print("==============================\n")

    input("Press ENTER when ready...")

    sequences = []

    for seq in range(samples_per_gesture):
        print(f"Recording sample {seq + 1}/{samples_per_gesture}")

        # --- Countdown ---
        for i in range(3, 0, -1):
            ret, frame = cap.read()
            frame = cv2.flip(frame, 1)
            cv2.putText(frame, f"Starting in {i}...", (150, 250),
                        cv2.FONT_HERSHEY_SIMPLEX, 2, (0, 255, 255), 4)
            cv2.imshow('Capture Gestures', frame)
            cv2.waitKey(1000)

        # --- Instruction Display ---
        instruction = "Hold still!" if gtype == 'static' else "Perform motion now!"
        start_time = time.time()
        frames = []

        while len(frames) < sequence_length:
            ret, frame = cap.read()
            if not ret:
                continue

            frame = cv2.flip(frame, 1)

            lm = extract_landmarks(frame)
            if lm is not None:
                frames.append(lm)

            cv2.putText(frame, f"{gesture} - {instruction}", (10, 40),
                        cv2.FONT_HERSHEY_SIMPLEX, 1.0, (0, 255, 0), 3)
            cv2.putText(frame, f"Sample {seq+1}/{samples_per_gesture}", (10, 80),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.8, (255, 255, 0), 2)

            elapsed = int(time.time() - start_time)
            cv2.putText(frame, f"Recording {elapsed}s", (10, 120),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 255, 255), 2)

            cv2.imshow('Capture Gestures', frame)

            if cv2.waitKey(1) & 0xFF == ord('q'):
                break

        sequences.append(np.array(frames))
        print(f"✅ Recorded sample {seq+1}/{samples_per_gesture}")

    # Save gesture sequences
    sequences = np.array(sequences)
    np.save(os.path.join(data_path, f'{gesture}.npy'), sequences)
    print(f"💾 Saved {gesture}.npy with shape {sequences.shape}")

cap.release()
cv2.destroyAllWindows()
print("\n🎉 All gestures recorded successfully!")
