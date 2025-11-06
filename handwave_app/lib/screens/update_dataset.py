import numpy as np
import os

data_path = 'data'
gestures = ['A', 'B', 'C']

for gesture in gestures:
    new_path = os.path.join(data_path, f'{gesture}_new.npy')
    old_path = os.path.join(data_path, f'{gesture}.npy')

    if not os.path.exists(new_path):
        print(f"⚠️ No new data found for {gesture}. Skipping.")
        continue

    new_data = np.load(new_path)
    if os.path.exists(old_path):
        old_data = np.load(old_path)
        combined = np.concatenate([old_data, new_data], axis=0)
        print(f"✅ Merged old ({old_data.shape}) + new ({new_data.shape}) for {gesture}")
    else:
        combined = new_data
        print(f"🆕 Created new dataset for {gesture} ({new_data.shape})")

    np.save(old_path, combined)
    os.remove(new_path)
    print(f"💾 Saved updated {gesture}.npy with shape {combined.shape}\n")

print("🎯 Dataset update complete! Ready to retrain your model.")
