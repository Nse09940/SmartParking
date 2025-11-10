# SmartParking ML — Собственная реализация Logistic Regression

## Описание

SmartParking ML предсказывает загруженность парковки на 3 категории:
- Low (0–20% занято)
- Medium (20–50% занято)
- High (50–100% занято)

Модель написана с нуля на NumPy, без зависимостей от sklearn.


## Структура проекта

SmartParking/
├── ml/
│   ├── model.py
│   ├── custom_model_weights.json
│   ├── custom_scaler_params.json
│   ├── predict.py
│   ├── finetune.py
│   └── README.md
│
├── data/
│   ├── SmartParking_Preprocessed.csv
│   └── new_parking_data.csv
│
└── requirements.txt


## Установка

pip install numpy pandas

Больше ничего не нужно!


## Быстрый старт

### 1. Прогноз для одного примера

from ml.model import CustomLogisticRegression, CustomScaler
from ml.predict import load_model_and_scaler, predict_single

model, scaler = load_model_and_scaler(
    'ml/custom_model_weights.json',
    'ml/custom_scaler_params.json'
)

data = [
    9,       # Hour (0-23)
    0,       # DayOfWeek (0=пн, 1=вт, ..., 6=вс)
    11,      # Month (1-12)
    6,       # DayOfMonth (1-31)
    4,       # Quarter (1-4)
    0,       # IsWeekend (0 или 1)
    1,       # Vehicle_Count
    1.0,     # Avg_Traffic_Level
    22,      # Avg_Weather_Temp
    0,       # Weather_Precipitation
    3,       # Avg_Parking_Duration
    0.15,    # EV_Percentage
    0.4, 0.3, 0.2, 0.1,  # Zone percentages
    0.3, 0.28, 0.25, 0.22, 0.20, 0.18,  # Lag features
    0.30, 0.25, 0.22, 0.20, 0.30  # Moving averages
]

result = predict_single(data, model, scaler)
print(result)

Output:
{
   'class': 'Medium',
   'confidence': 0.85,
   'all_probabilities': {'Low': 0.1, 'Medium': 0.85, 'High': 0.05}
}


### 2. Прогноз для много примеров (DataFrame)

import pandas as pd
from ml.predict import load_model_and_scaler, predict_batch

model, scaler = load_model_and_scaler(...)

df = pd.read_csv('data/SmartParking_Preprocessed.csv')
results = predict_batch(df, model.feature_names, model, scaler)

print(results[['Hour', 'DayOfWeek', 'Prediction', 'Confidence']])


## Признаки (Features) — 26 штук

Модель принимает 26 признаков В ЭТОМ ПОРЯДКЕ:

1. Hour (0-23) — час дня
2. DayOfWeek (0-6) — день недели (0=пн, 6=вс)
3. Month (1-12) — месяц
4. DayOfMonth (1-31) — день месяца
5. Quarter (1-4) — квартал года
6. IsWeekend (0-1) — выходной? (1=да, 0=нет)
7. Vehicle_Count (1+) — количество машин
8. Avg_Traffic_Level (0-2) — уровень трафика (0=Low, 1=Medium, 2=High)
9. Avg_Weather_Temp (-10 до 40) — температура (°C)
10. Weather_Precipitation (0-1) — осадки? (1=да, 0=нет)
11. Avg_Parking_Duration (0+) — средняя длительность парковки (часы)
12. EV_Percentage (0-1) — процент электромобилей
13-16. Zone_A_Pct, Zone_B_Pct, Zone_C_Pct, Zone_D_Pct (0-1) — процент машин в каждой зоне
17-22. Occupancy_Lag_1h, 2h, 3h, 6h, 12h, 24h (0-1) — загруженность в прошлом
23-26. Occupancy_MA_3h, 6h, 12h, 24h (0-1) — скользящее среднее


## Дообучение модели (Fine-tuning)

### Что такое дообучение?

Дообучение — это не переобучение с нуля, а добавление новых знаний к уже обученной модели.

ВАРИАНТ 1: ПРОСТОЕ ДООБУЧЕНИЕ

from ml.finetune import finetune_model

finetune_model(
    current_model_file='ml/custom_model_weights.json',
    current_scaler_file='ml/custom_scaler_params.json',
    new_data_file='data/new_parking_data.csv',
    output_model_file='ml/custom_model_weights.json',
    learning_rate=0.01,
    iterations=100
)

Это обновит модель. Старые веса не будут потеряны!


ВАРИАНТ 2: НЕПРЕРЫВНОЕ ДООБУЧЕНИЕ (для Production)

from ml.finetune import continuous_finetune

continuous_finetune(
    current_model_file='ml/custom_model_weights.json',
    current_scaler_file='ml/custom_scaler_params.json',
    new_data_file='data/new_parking_data.csv',
    output_model_file='ml/custom_model_weights.json',
    batch_size=10,
    learning_rate=0.005
)


### Шаг 1: Подготовь новые данные

Создай файл new_parking_data.csv с теми же колонками:

DateTime,Hour,DayOfWeek,Month,DayOfMonth,Quarter,IsWeekend,Occupancy_Rate,Vehicle_Count,Avg_Traffic_Level,Avg_Weather_Temp,Weather_Precipitation,Avg_Parking_Duration,EV_Percentage,Zone_A_Pct,Zone_B_Pct,Zone_C_Pct,Zone_D_Pct,Occupancy_Lag_1h,Occupancy_Lag_2h,Occupancy_Lag_3h,Occupancy_Lag_6h,Occupancy_Lag_12h,Occupancy_Lag_24h,Occupancy_MA_3h,Occupancy_MA_6h,Occupancy_MA_12h,Occupancy_MA_24h,Occupancy_Category,Occupancy_Category_Encoded
2024-11-06 09:00:00,9,2,11,6,4,0,0.55,1,1.0,21,0,2.5,0.12,0.42,0.28,0.2,0.1,0.50,0.45,0.42,0.40,0.35,0.38,0.42,0.40,0.38,0.35,High,2

Минимум 5 примеров, лучше 50+.


### Параметры дообучения

learning_rate=0.01
  0.001 = очень медленно (безопасно)
  0.01  = нормально (стандарт)
  0.1   = быстро (может испортить)

iterations=100
  Обычно 100 достаточно
  Можно 200 если много новых данных

batch_size=10
  Для continuous_finetune
  Меньше = стабильнее, но медленнее
  Больше = быстрее, но менее стабильно


## Как работает модель внутри?

### 1. Softmax функция (преобразует числа в вероятности)

Input: [2.5, 1.0, 0.2]
Output: [0.75, 0.20, 0.05]  (сумма = 1.0)


### 2. Cross-Entropy Loss (ошибка модели)

Показывает насколько плохо модель предсказывает. Чем меньше — тем лучше.


### 3. Gradient Descent (обучение)

1. Forward pass: предсказываем y_pred = softmax(X @ weights)
2. Backward pass: вычисляем ошибку и градиенты
3. Update: weights = weights - learning_rate * gradient
4. Повторяем 500 раз


## API Reference

### CustomLogisticRegression

model = CustomLogisticRegression(learning_rate=0.1, iterations=500)

model.fit(X_train, y_train)

predictions = model.predict(X_test)

probabilities = model.predict_proba(X_test)

model.save_weights('model.json')

model.load_weights('model.json')


### CustomScaler

scaler = CustomScaler()

X_scaled = scaler.fit_transform(X_train)

X_new_scaled = scaler.transform(X_test)

scaler.save('scaler.json')

scaler.load('scaler.json')


## Проблемы и решения

Проблема: Accuracy низкий (<70%)
Решение: Добавь больше данных, или измени learning_rate на 0.05

Проблема: Модель не загружается
Решение: Проверь что файлы JSON существуют в нужной папке

Проблема: Ошибка неверное количество признаков
Решение: Проверь что передаешь ровно 26 признаков в правильном порядке

Проблема: CSV не читается
Решение: Убедись что кодировка UTF-8 и данные разделены запятыми


## Точность модели

На текущих данных (976 примеров):
- Accuracy: 87.76%
- Ошибок: 24 из 196 тестовых примеров
- Готовность к production: ДА


## Когда дообучать?

- После каждой недели новых данных
- Когда точность упадет ниже 85%
- Когда заметишь неправильные предсказания
- Перед важными периодами (праздники, события)


## График дообучения (автоматическое)

import schedule
import time

def finetune_weekly():
    finetune_model(...)
    print(f"Дообучение в {time.strftime('%Y-%m-%d %H:%M:%S')}")

schedule.every().sunday.at("23:00").do(finetune_weekly)

while True:
    schedule.run_pending()
    time.sleep(60)


## Лицензия

MIT — используй как угодно
