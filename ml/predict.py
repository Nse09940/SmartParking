import numpy as np
import json
import os
import sys

# Add current directory to path to import local model module
current_dir = os.path.dirname(os.path.abspath(__file__))
if current_dir not in sys.path:
    sys.path.insert(0, current_dir)

from model import CustomLogisticRegression, CustomScaler

# Pandas only needed for batch predictions (not used in API)
try:
    import pandas as pd
    PANDAS_AVAILABLE = True
except ImportError:
    PANDAS_AVAILABLE = False


def load_model_and_scaler(model_file, scaler_file):
    """Загружаем сохраненную модель и нормализатор"""
    model = CustomLogisticRegression()
    model.load_weights(model_file)

    scaler = CustomScaler()
    scaler.load(scaler_file)

    return model, scaler


def predict_single(input_data, model, scaler):
    """
    Предсказание для одного примера.

    input_data: список из 26 значений
    Порядок признаков:
    [Hour, DayOfWeek, Month, DayOfMonth, Quarter, IsWeekend,
     Vehicle_Count, Avg_Traffic_Level, Avg_Weather_Temp, Weather_Precipitation,
     Avg_Parking_Duration, EV_Percentage,
     Zone_A_Pct, Zone_B_Pct, Zone_C_Pct, Zone_D_Pct,
     Occupancy_Lag_1h, Occupancy_Lag_2h, Occupancy_Lag_3h,
     Occupancy_Lag_6h, Occupancy_Lag_12h, Occupancy_Lag_24h,
     Occupancy_MA_3h, Occupancy_MA_6h, Occupancy_MA_12h, Occupancy_MA_24h]
    """
    input_array = np.array([input_data])
    input_scaled = scaler.transform(input_array)

    prediction = model.predict(input_scaled)[0]
    probabilities = model.predict_proba(input_scaled)[0]

    class_map = {0: 'Low', 1: 'Medium', 2: 'High'}

    return {
        'class': class_map[prediction],
        'class_code': int(prediction),
        'confidence': float(probabilities[prediction]),
        'all_probabilities': {
            'Low': float(probabilities[0]),
            'Medium': float(probabilities[1]),
            'High': float(probabilities[2])
        }
    }


def predict_batch(df, feature_names, model, scaler):
    """
    Предсказание для много примеров (DataFrame).

    df: pandas DataFrame с колонками = признаки
    feature_names: список имён признаков в правильном порядке
    """
    if not PANDAS_AVAILABLE:
        raise ImportError("pandas is required for batch predictions. Install it with: pip install pandas")

    X = df[feature_names].values
    X_scaled = scaler.transform(X)

    predictions = model.predict(X_scaled)
    probabilities = model.predict_proba(X_scaled)

    class_map = {0: 'Low', 1: 'Medium', 2: 'High'}

    result_df = df.copy()
    result_df['Prediction'] = [class_map[p] for p in predictions]
    result_df['Confidence'] = probabilities.max(axis=1)
    result_df['Pred_Low'] = probabilities[:, 0]
    result_df['Pred_Medium'] = probabilities[:, 1]
    result_df['Pred_High'] = probabilities[:, 2]

    return result_df


# ПРИМЕР ИСПОЛЬЗОВАНИЯ
if __name__ == '__main__':
    # 1. Загружаем модель
    model, scaler = load_model_and_scaler(
        'custom_model_weights.json',
        'custom_scaler_params.json'
    )

    # 2. Предсказание для одного примера (пятница, 17:00)
    example = [
        17,  # Hour
        4,  # DayOfWeek (4 = Friday)
        11,  # Month
        6,  # DayOfMonth
        4,  # Quarter
        0,  # IsWeekend
        1,  # Vehicle_Count
        1.0,  # Avg_Traffic_Level
        22,  # Avg_Weather_Temp
        0,  # Weather_Precipitation
        3,  # Avg_Parking_Duration
        0.15,  # EV_Percentage
        0.4, 0.3, 0.2, 0.1,  # Zones
        0.3, 0.28, 0.25, 0.22, 0.20, 0.18,  # Lags
        0.30, 0.25, 0.22, 0.20, 0.30  # MAs
    ]

    result = predict_single(example, model, scaler)
    print("Результат:")
    print(f"Загруженность: {result['class']}")
    print(f"Уверенность: {result['confidence']:.1%}")
    print(f"Все вероятности: {result['all_probabilities']}")

    # 3. Batch предсказание из CSV
    df = pd.read_csv('SmartParking_Preprocessed.csv')
    feature_names = model.feature_names

    results = predict_batch(df.head(100), feature_names, model, scaler)
    print("\nПервые 5 предсказаний:")
    print(results[['Hour', 'DayOfWeek', 'Prediction', 'Confidence']].head())
