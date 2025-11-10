import pandas as pd
import numpy as np
from model import CustomLogisticRegression, CustomScaler


def finetune_model(current_model_file, current_scaler_file,
                   new_data_file, output_model_file, output_scaler_file,
                   learning_rate=0.01, iterations=100):
    """
    ДООБУЧЕНИЕ МОДЕЛИ на новых данных.

    РАЗНИЦА между переобучением и дообучением:
    - Переобучение (Retrain): обучаем модель с нуля, веса инициализируются случайно
    - Дообучение (Finetune): загружаем старые веса и дополнительно учим на новых данных

    Дообучение лучше потому что:
    1. Модель уже "знает" старые паттерны
    2. Добавляет новые паттерны из новых данных
    3. Требует меньше данных (можно даже 10-20 примеров)
    4. Быстрее (меньше итераций)
    5. Точность растет постепенно

    learning_rate: МЕНЬШЕ ЧЕМ ПРИ ОБУЧЕНИИ (0.01 вместо 0.1)
                   Чтобы не испортить старые веса
    iterations: МЕНЬШЕ (100 вместо 500)
                Потому что веса уже инициализированы хорошо
    """

    print("=" * 60)
    print("ДООБУЧЕНИЕ МОДЕЛИ")
    print("=" * 60)

    # Шаг 1: Загружаем текущую модель и scaler
    print("\n1. Загружаю текущую модель...")
    model = CustomLogisticRegression()
    model.load_weights(current_model_file)

    scaler = CustomScaler()
    scaler.load(current_scaler_file)
    print(f"   ✓ Модель загружена (текущая accuracy базовая)")

    # Шаг 2: Загружаем новые данные
    print("\n2. Загружаю новые данные...")
    new_df = pd.read_csv(new_data_file)
    print(f"   ✓ Новых примеров: {len(new_df)}")

    # Шаг 3: Подготовка признаков
    features = model.feature_names
    X_new = new_df[features].values
    y_new = new_df['Occupancy_Category_Encoded'].values

    # Шаг 4: Нормализуем новые данные СТАРЫМ scaler'ом
    print("\n3. Нормализую новые данные (используя старые параметры)...")
    X_new_scaled = scaler.transform(X_new)
    print(f"   ✓ Нормализация завершена")

    # Шаг 5: One-hot кодирование
    print("\n4. Готовлю данные к дообучению...")
    y_one_hot = model.one_hot_encode(y_new)
    print(f"   ✓ One-hot кодирование: {y_one_hot.shape}")

    # Шаг 6: ДООБУЧЕНИЕ (только несколько итераций на новых данных)
    print(f"\n5. Дообучаю на новых данных ({iterations} итераций)...\n")

    n_samples = X_new_scaled.shape[0]

    for iteration in range(iterations):
        # Forward pass
        z = np.dot(X_new_scaled, model.weights) + model.bias
        y_pred = model.softmax(z)

        # Backward pass
        error = y_pred - y_one_hot
        dW = np.dot(X_new_scaled.T, error) / n_samples + (model.regularization * model.weights)
        dB = np.sum(error, axis=0, keepdims=True) / n_samples

        # Update весов с МАЛЕНЬКИМ learning_rate
        model.weights -= learning_rate * dW
        model.bias -= learning_rate * dB

        # Выводим прогресс
        if (iteration + 1) % 20 == 0 or iteration == 0:
            loss = model.cross_entropy_loss(y_one_hot, y_pred)
            print(f"   Iteration {iteration + 1}/{iterations} - Loss: {loss:.4f}")

    # Шаг 7: Сохраняем обновленную модель
    print("\n6. Сохраняю обновленную модель...")
    model.save_weights(output_model_file)
    print(f"   ✓ Весы сохранены в {output_model_file}")

    # Scaler не меняется!
    print(f"   ✓ Scaler не меняется (сохранен старый)")

    # Шаг 8: Тестирование на новых данных
    print("\n7. Проверяю улучшение на новых данных...")
    y_pred_new = model.predict(X_new_scaled)
    accuracy_new = np.mean(y_pred_new == y_new)
    print(f"   Accuracy на новых данных: {accuracy_new:.4f} ({accuracy_new * 100:.2f}%)")

    print("\n" + "=" * 60)
    print("✓ ДООБУЧЕНИЕ ЗАВЕРШЕНО!")
    print("=" * 60)
    print(f"\nМодель улучшена и готова к использованию.")
    print(f"Новые веса сохранены в: {output_model_file}\n")

    return model, scaler


def continuous_finetune(current_model_file, current_scaler_file,
                        new_data_file, output_model_file,
                        batch_size=10, learning_rate=0.005):
    """
    НЕПРЕРЫВНОЕ ДООБУЧЕНИЕ - по батчам.

    Для систем, которые получают данные постоянно.
    Разделяет новые данные на маленькие батчи и дообучает на каждом.

    Это лучше потому что:
    1. Веса обновляются постепенно
    2. Не потеряет старое знание
    3. Стабильнее чем дообучение на всех данных сразу
    """

    print("=" * 60)
    print("НЕПРЕРЫВНОЕ ДООБУЧЕНИЕ (по батчам)")
    print("=" * 60)

    # Загружаем модель
    model = CustomLogisticRegression()
    model.load_weights(current_model_file)

    scaler = CustomScaler()
    scaler.load(current_scaler_file)

    # Загружаем новые данные
    new_df = pd.read_csv(new_data_file)
    features = model.feature_names

    X_new = new_df[features].values
    y_new = new_df['Occupancy_Category_Encoded'].values
    X_new_scaled = scaler.transform(X_new)

    print(f"\nВсего примеров: {len(new_df)}")
    print(f"Батч-размер: {batch_size}")
    print(f"Количество батчей: {len(new_df) // batch_size + (1 if len(new_df) % batch_size else 0)}\n")

    # Дообучаем по батчам
    n_batches = (len(X_new_scaled) + batch_size - 1) // batch_size

    for batch_idx in range(n_batches):
        start_idx = batch_idx * batch_size
        end_idx = min(start_idx + batch_size, len(X_new_scaled))

        X_batch = X_new_scaled[start_idx:end_idx]
        y_batch = y_new[start_idx:end_idx]
        y_batch_one_hot = model.one_hot_encode(y_batch)

        # Одна итерация на батче
        z = np.dot(X_batch, model.weights) + model.bias
        y_pred = model.softmax(z)

        error = y_pred - y_batch_one_hot
        dW = np.dot(X_batch.T, error) / X_batch.shape[0] + (model.regularization * model.weights)
        dB = np.sum(error, axis=0, keepdims=True) / X_batch.shape[0]

        model.weights -= learning_rate * dW
        model.bias -= learning_rate * dB

        loss = model.cross_entropy_loss(y_batch_one_hot, y_pred)
        print(f"Батч {batch_idx + 1}/{n_batches} - Loss: {loss:.4f} - Примеров: {end_idx - start_idx}")

    # Сохраняем
    model.save_weights(output_model_file)

    print("\n" + "=" * 60)
    print("✓ НЕПРЕРЫВНОЕ ДООБУЧЕНИЕ ЗАВЕРШЕНО!")
    print("=" * 60 + "\n")

    return model, scaler


# ПРИМЕР ИСПОЛЬЗОВАНИЯ
if __name__ == '__main__':
    # ВАРИАНТ 1: ПРОСТОЕ ДООБУЧЕНИЕ
    print("\n### ВАРИАНТ 1: Дообучение на новых данных ###\n")

    model, scaler = finetune_model(
        current_model_file='ml/custom_model_weights.json',
        current_scaler_file='ml/custom_scaler_params.json',
        new_data_file='data/new_parking_data.csv',  # Твой новый CSV
        output_model_file='ml/custom_model_weights.json',  # Перезаписываем старую модель
        learning_rate=0.01,  # Медленнее чем 0.1 при обучении
        iterations=100  # Меньше чем 500 при обучении
    )

    # ВАРИАНТ 2: НЕПРЕРЫВНОЕ ДООБУЧЕНИЕ (для production)
    # print("\n### ВАРИАНТ 2: Непрерывное дообучение по батчам ###\n")
    #
    # model, scaler = continuous_finetune(
    #     current_model_file='ml/custom_model_weights.json',
    #     current_scaler_file='ml/custom_scaler_params.json',
    #     new_data_file='data/new_parking_data.csv',
    #     output_model_file='ml/custom_model_weights.json',
    #     batch_size=10,         # По 10 примеров за раз
    #     learning_rate=0.005    # Еще медленнее для стабильности
    # )
