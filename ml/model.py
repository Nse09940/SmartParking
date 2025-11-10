import numpy as np
import json


class CustomScaler:
    """
    Нормализация данных (StandardScaler).
    Преобразует данные: (X - mean) / std
    Это необходимо чтобы все признаки были в одном масштабе.
    """

    def __init__(self):
        self.mean = None  # Среднее значение каждого признака
        self.std = None  # Стандартное отклонение каждого признака

    def fit(self, X):
        """Вычисляем среднее и std на обучающих данных"""
        self.mean = np.mean(X, axis=0)
        self.std = np.std(X, axis=0)
        return self

    def transform(self, X):
        """Нормализуем данные"""
        return (X - self.mean) / (self.std + 1e-15)

    def fit_transform(self, X):
        """Fit + Transform за раз"""
        self.fit(X)
        return self.transform(X)

    def save(self, filename):
        """Сохраняем параметры в JSON"""
        scaler_dict = {
            'mean': self.mean.tolist(),
            'std': self.std.tolist()
        }
        with open(filename, 'w') as f:
            json.dump(scaler_dict, f)
        print(f"✓ Scaler сохранён в {filename}")

    def load(self, filename):
        """Загружаем параметры из JSON"""
        with open(filename, 'r') as f:
            scaler_dict = json.load(f)
        self.mean = np.array(scaler_dict['mean'])
        self.std = np.array(scaler_dict['std'])
        print(f"✓ Scaler загружен из {filename}")


class CustomLogisticRegression:
    """
    Logistic Regression для классификации 3 классов (Low, Medium, High).

    КАК ЭТО РАБОТАЕТ:
    1. Инициализируем весы (веса = коэффициенты для каждого признака)
    2. Forward pass: вычисляем z = X * weights + bias
    3. Применяем Softmax: превращаем числа в вероятности (0-1)
    4. Backward pass: вычисляем ошибку и обновляем весы
    5. Повторяем 500 итераций (Gradient Descent)

    Результат: модель учится предсказывать класс с высокой точностью.
    """

    def __init__(self, learning_rate=0.01, iterations=500, regularization=0.01):
        self.learning_rate = learning_rate  # Скорость обучения (0.1 = быстро)
        self.iterations = iterations  # Количество итераций (500)
        self.regularization = regularization  # Регуляризация (предотвращает переобучение)
        self.weights = None
        self.bias = None
        self.classes = None
        self.feature_names = None

    def softmax(self, z):
        """
        Softmax преобразует числа в вероятности.
        Например: [2.1, 1.0, 0.5] -> [0.7, 0.2, 0.1] (сумма = 1.0)
        """
        exp_z = np.exp(z - np.max(z, axis=1, keepdims=True))
        return exp_z / np.sum(exp_z, axis=1, keepdims=True)

    def cross_entropy_loss(self, y_true, y_pred):
        """
        Потеря (Loss) показывает ошибку модели.
        Чем меньше loss, тем лучше модель.
        """
        n_samples = y_true.shape[0]
        loss = -np.sum(y_true * np.log(y_pred + 1e-15)) / n_samples
        return loss

    def one_hot_encode(self, y):
        """
        Преобразуем классы [0, 1, 2] в one-hot формат:
        0 -> [1, 0, 0]
        1 -> [0, 1, 0]
        2 -> [0, 0, 1]
        """
        n_classes = len(self.classes)
        n_samples = len(y)
        one_hot = np.zeros((n_samples, n_classes))
        for i, val in enumerate(y):
            class_idx = np.where(self.classes == val)[0][0]
            one_hot[i, class_idx] = 1
        return one_hot

    def fit(self, X, y):
        """
        ОБУЧЕНИЕ МОДЕЛИ
        X: признаки (780, 26) - 780 примеров, 26 признаков
        y: классы (780,) - 0, 1 или 2
        """
        n_samples, n_features = X.shape
        self.classes = np.unique(y)
        n_classes = len(self.classes)

        # Инициализируем веса маленькими случайными числами
        self.weights = np.random.randn(n_features, n_classes) * 0.01
        self.bias = np.zeros((1, n_classes))

        # One-hot кодирование
        y_one_hot = self.one_hot_encode(y)

        # GRADIENT DESCENT - основной цикл обучения
        for iteration in range(self.iterations):
            # 1. FORWARD PASS: предсказание
            z = np.dot(X, self.weights) + self.bias
            y_pred = self.softmax(z)

            # 2. BACKWARD PASS: вычисляем градиенты (направление для обновления весов)
            error = y_pred - y_one_hot
            dW = np.dot(X.T, error) / n_samples + (self.regularization * self.weights)
            dB = np.sum(error, axis=0, keepdims=True) / n_samples

            # 3. UPDATE: обновляем веса (двигаемся в направлении градиента)
            self.weights -= self.learning_rate * dW
            self.bias -= self.learning_rate * dB

            # Выводим прогресс каждые 100 итераций
            if (iteration + 1) % 100 == 0:
                loss = self.cross_entropy_loss(y_one_hot, y_pred)
                print(f"Iteration {iteration + 1}/{self.iterations} - Loss: {loss:.4f}")

    def predict_proba(self, X):
        """Вероятности для каждого класса (0-1)"""
        z = np.dot(X, self.weights) + self.bias
        return self.softmax(z)

    def predict(self, X):
        """Финальный класс (0, 1 или 2)"""
        proba = self.predict_proba(X)
        class_indices = np.argmax(proba, axis=1)
        return self.classes[class_indices]

    def save_weights(self, filename):
        """Сохраняем модель в JSON"""
        weights_dict = {
            'weights': self.weights.tolist(),
            'bias': self.bias.tolist(),
            'classes': self.classes.tolist(),
            'feature_names': self.feature_names,
            'learning_rate': self.learning_rate,
            'regularization': self.regularization
        }
        with open(filename, 'w') as f:
            json.dump(weights_dict, f)
        print(f"✓ Модель сохранена в {filename}")

    def load_weights(self, filename):
        """Загружаем модель из JSON"""
        with open(filename, 'r') as f:
            weights_dict = json.load(f)
        self.weights = np.array(weights_dict['weights'])
        self.bias = np.array(weights_dict['bias'])
        self.classes = np.array(weights_dict['classes'])
        self.feature_names = weights_dict['feature_names']
        self.learning_rate = weights_dict['learning_rate']
        self.regularization = weights_dict['regularization']
        print(f"✓ Модель загружена из {filename}")
