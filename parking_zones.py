import sys

sys.path.insert(0, 'ml/')
import pandas as pd
import numpy as np
from predict import load_model_and_scaler

model, scaler = load_model_and_scaler('ml/custom_model_weights.json', 'ml/custom_scaler_params.json')
df = pd.read_csv('data/SmartParking_Preprocessed.csv')
df['DateTime'] = pd.to_datetime(df['DateTime'])


def print_comparison_map(real_map, pred_map, datetime_str, day_name, real_occ, pred_occ):
    """Выводит две карты рядом: реальная и прогнозируемая"""

    print("\n" + "=" * 120)
    print(f"ДАТА И ВРЕМЯ: {datetime_str} ({day_name})")
    print("=" * 120)

    print(f"\n{'РЕАЛЬНАЯ КАРТА':<55} {'ПРОГНОЗ МОДЕЛИ':<55}")
    print(f"{'(из датасета)':<55} {'(ML prediction)':<55}")
    print("-" * 120)

    for row in range(5):
        # Реальная карта - номера мест
        real_id_line = ""
        for col in range(10):
            spot_id = row * 10 + col + 1
            real_id_line += f"[{spot_id:2d}]"

        # Прогнозируемая карта - номера мест
        pred_id_line = ""
        for col in range(10):
            spot_id = row * 10 + col + 1
            pred_id_line += f"[{spot_id:2d}]"

        print(f"{real_id_line:<55} {pred_id_line:<55}")

        # Реальная карта - иконки
        real_icon_line = ""
        for col in range(10):
            spot_id = row * 10 + col + 1
            icon = real_map[spot_id]
            real_icon_line += f" {icon} "

        # Прогнозируемая карта - иконки
        pred_icon_line = ""
        for col in range(10):
            spot_id = row * 10 + col + 1
            icon = pred_map[spot_id]
            pred_icon_line += f" {icon} "

        print(f"{real_icon_line:<55} {pred_icon_line:<55}")
        print()

    # Статистика
    real_occupied = sum(1 for v in real_map.values() if v == '🔴')
    pred_occupied = sum(1 for v in pred_map.values() if v == '🔴')

    print("-" * 120)
    print(f"{'Занято: ' + str(real_occupied) + '/50 (' + str(int(real_occ * 100)) + '%)':<55} "
          f"{'Занято: ' + str(pred_occupied) + '/50 (' + str(int(pred_occ * 100)) + '%)':<55}")
    print(f"{'Свободно: ' + str(50 - real_occupied) + '/50':<55} {'Свободно: ' + str(50 - pred_occupied) + '/50':<55}")

    error = abs(pred_occ - real_occ) * 100
    print(f"\nОШИБКА ПРОГНОЗА: {error:.1f}%")
    print("=" * 120)


def generate_parking_map(occupancy_rate, seed):
    """Генерирует карту парковки на основе процента занятости"""
    num_occupied = int(50 * occupancy_rate)

    all_spots = list(range(1, 51))
    np.random.seed(seed)
    np.random.shuffle(all_spots)

    parking_map = {}
    for i, spot_id in enumerate(all_spots):
        parking_map[spot_id] = '🔴' if i < num_occupied else '🟢'

    return parking_map


# Берем 3 случайных примера из датасета
np.random.seed(42)
test_indices = np.random.choice(len(df), size=3, replace=False)

print("\n" + "=" * 120)
print("СРАВНЕНИЕ: РЕАЛЬНАЯ КАРТА vs ПРОГНОЗ МОДЕЛИ")
print("=" * 120)

day_names = ['Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье']

for idx in test_indices:
    row = df.iloc[idx]

    # Реальные данные
    real_occupancy = row['Occupancy_Rate']

    # Формируем признаки для модели
    features = [
        row['Hour'], row['DayOfWeek'], row['Month'], row['DayOfMonth'],
        row['Quarter'], row['IsWeekend'], row['Vehicle_Count'],
        row['Avg_Traffic_Level'], row['Avg_Weather_Temp'],
        row['Weather_Precipitation'], row['Avg_Parking_Duration'],
        row['EV_Percentage'], row['Zone_A_Pct'], row['Zone_B_Pct'],
        row['Zone_C_Pct'], row['Zone_D_Pct'], row['Occupancy_Lag_1h'],
        row['Occupancy_Lag_2h'], row['Occupancy_Lag_3h'],
        row['Occupancy_Lag_6h'], row['Occupancy_Lag_12h'],
        row['Occupancy_Lag_24h'], row['Occupancy_MA_3h'],
        row['Occupancy_MA_6h'], row['Occupancy_MA_12h'],
        row['Occupancy_MA_24h']
    ]

    X = np.array([features], dtype=np.float64)
    X_scaled = scaler.transform(X)

    # Получаем прогноз
    probs = model.predict_proba(X_scaled)[0]
    pred_occupancy = probs[0] * 0.15 + probs[1] * 0.50 + probs[2] * 0.85

    # Генерируем карты
    seed = int(row['Hour']) * 1000 + int(row['DayOfWeek']) * 100
    real_map = generate_parking_map(real_occupancy, seed)
    pred_map = generate_parking_map(pred_occupancy, seed + 1)

    # Форматируем вывод
    datetime_str = row['DateTime'].strftime('%Y-%m-%d %H:%M')
    day_name = day_names[int(row['DayOfWeek'])]

    print_comparison_map(real_map, pred_map, datetime_str, day_name, real_occupancy, pred_occupancy)

print("\n\nЛегенда: 🟢 = свободно | 🔴 = занято")
print("=" * 120)
