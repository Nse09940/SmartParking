#!/bin/bash

echo "╔════════════════════════════════════════════════════════════╗"
echo "║          SmartParking - Запуск приложения                  ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

cd /home/ruslan/ITMO/Phisics/SmartParking/smart_parking_app

echo "📱 Проверка подключенных устройств..."
flutter devices

echo ""
echo "🚀 Запуск приложения..."
echo "   (Это займет 1-2 минуты при первом запуске)"
echo ""

flutter run

