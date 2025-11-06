import numpy as np
import json
from tensorflow.keras.models import Model
from tensorflow.keras.layers import Input, Dense, LSTM, TimeDistributed, Bidirectional, Dropout
from tensorflow.keras.callbacks import EarlyStopping
from tensorflow.keras.utils import to_categorical
from sklearn.model_selection import train_test_split

# -------- LOAD DATA --------
gestures = ['A', 'B', 'HELLO', 'ILOVEYOU']
X, y = [], []

for idx, gesture in enumerate(gestures):
    data = np.load(f"data/{gesture}.npy")
    X.append(data)
    y.append(np.full((data.shape[0],), idx))

X = np.concatenate(X, axis=0)
y = np.concatenate(y, axis=0)
y_cat = to_categorical(y, num_classes=len(gestures))
print(f"✅ Loaded dataset: X={X.shape}, y={y_cat.shape}")

# -------- SPLIT DATA --------
X_train, X_val, y_train, y_val = train_test_split(X, y_cat, test_size=0.15, random_state=42, stratify=y)

# -------- MODEL --------
T, D = X.shape[1], X.shape[2]
inp = Input(shape=(T, D))
x = TimeDistributed(Dense(128, activation='relu'))(inp)
x = Dropout(0.3)(x)
x = Bidirectional(LSTM(128, return_sequences=True))(x)
x = Dropout(0.3)(x)
x = Bidirectional(LSTM(64))(x)
x = Dense(128, activation='relu')(x)
x = Dropout(0.3)(x)
out = Dense(len(gestures), activation='softmax')(x)

model = Model(inp, out)
model.compile(optimizer='adam', loss='categorical_crossentropy', metrics=['accuracy'])
model.summary()

# -------- TRAIN --------
es = EarlyStopping(monitor='val_loss', patience=10, restore_best_weights=True)
model.fit(X_train, y_train, validation_data=(X_val, y_val), epochs=100, batch_size=32, callbacks=[es])

# -------- SAVE --------
model.save('gesture_classifier.h5')
with open("labels.json", "w") as f:
    json.dump(gestures, f)
print("💾 Model saved as gesture_classifier.h5 and labels.json")
