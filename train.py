import sys

sys.path.insert(0, 'ml/')
import pandas as pd
import numpy as np
from model import CustomLogisticRegression, CustomScaler

print("Обучаю модель с балансировкой классов...")

df = pd.read_csv('data/SmartParking_Preprocessed.csv')

features = ['Hour', 'DayOfWeek', 'Month', 'DayOfMonth', 'Quarter', 'IsWeekend',
            'Vehicle_Count', 'Avg_Traffic_Level', 'Avg_Weather_Temp', 'Weather_Precipitation',
            'Avg_Parking_Duration', 'EV_Percentage', 'Zone_A_Pct', 'Zone_B_Pct', 'Zone_C_Pct',
            'Zone_D_Pct', 'Occupancy_Lag_1h', 'Occupancy_Lag_2h', 'Occupancy_Lag_3h',
            'Occupancy_Lag_6h', 'Occupancy_Lag_12h', 'Occupancy_Lag_24h', 'Occupancy_MA_3h',
            'Occupancy_MA_6h', 'Occupancy_MA_12h', 'Occupancy_MA_24h']

X = df[features].values
y = df['Occupancy_Category_Encoded'].values

# Балансировка: дублируем редкие классы
class_counts = np.bincount(y)
max_count = class_counts.max()

X_balanced = []
y_balanced = []

for cls in range(len(class_counts)):
    cls_mask = (y == cls)
    X_cls = X[cls_mask]
    y_cls = y[cls_mask]

    # Дублируем до максимального количества
    repeats = max_count // len(X_cls)
    remainder = max_count % len(X_cls)

    X_balanced.append(np.repeat(X_cls, repeats, axis=0))
    y_balanced.append(np.repeat(y_cls, repeats))

    if remainder > 0:
        indices = np.random.choice(len(X_cls), remainder, replace=False)
        X_balanced.append(X_cls[indices])
        y_balanced.append(y_cls[indices])

X = np.vstack(X_balanced)
y = np.concatenate(y_balanced)

# Перемешиваем
shuffle_idx = np.random.permutation(len(X))
X = X[shuffle_idx]
y = y[shuffle_idx]

split_idx = int(len(X) * 0.8)
X_train, X_test = X[:split_idx], X[split_idx:]
y_train, y_test = y[:split_idx], y[split_idx:]

scaler = CustomScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

model = CustomLogisticRegression(learning_rate=0.05, iterations=1000, regularization=0.01)
model.classes = np.array([0, 1, 2])
model.feature_names = features
model.fit(X_train_scaled, y_train)

y_pred = model.predict(X_test_scaled)
accuracy = np.mean(y_pred == y_test)

print(f"\nТочность: {accuracy * 100:.1f}%")
print(f"Размер обучающей выборки: {len(X_train)}")

model.save_weights('ml/custom_model_weights.json')
scaler.save('ml/custom_scaler_params.json')

print("✓ Модель обучена и сохранена")
