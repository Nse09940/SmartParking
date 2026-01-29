#!/bin/bash

echo "╔════════════════════════════════════════════════════════════╗"
echo "║       SmartParking - Запуск Flutter в Chrome              ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

cd /home/ruslan/ITMO/Phisics/SmartParking/smart_parking_app

echo "📦 Проверка зависимостей Flutter..."
flutter pub get

echo ""
echo "🌐 Запуск приложения в Chrome..."
echo "   (Первый запуск может занять 1-2 минуты)"
echo ""
echo "✨ После запуска откроется Chrome с приложением"
echo "   API сервер должен быть запущен: bash run_api.sh"
echo ""

# Запуск в Chrome
flutter run -d chrome

