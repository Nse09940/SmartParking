#!/bin/bash

echo "========================================="
echo "   SmartParking - Простой запуск"
echo "========================================="
echo ""

cd /home/ruslan/ITMO/Phisics/SmartParking

# Шаг 1: Удаляем старый venv если есть проблемы
echo "Проверка виртуального окружения..."
if [ -d "venv" ]; then
    echo "venv существует, переиспользуем..."
else
    echo "Создаём новый venv..."
    python3 -m venv venv
fi

# Шаг 2: Активация venv
echo "Активация venv..."
source venv/bin/activate

# Шаг 3: Установка зависимостей БЕЗ pandas (он не нужен для API!)
echo "Установка зависимостей..."
pip install --quiet flask flask-cors numpy

# Проверка что всё установлено
if ! python3 -c "import flask, flask_cors, numpy" 2>/dev/null; then
    echo "Ошибка установки пакетов!"
    exit 1
fi

echo ""
echo "✓ Все зависимости установлены!"
echo ""
echo "========================================="
echo "   Запуск API сервера..."
echo "========================================="
echo ""
echo "API будет доступен по адресу: http://localhost:5000"
echo "Для остановки нажмите Ctrl+C"
echo ""

# Запуск API
python3 api_server.py

