@echo off
echo ================================================================
echo        SmartParking - Запуск Flutter в Chrome
echo ================================================================
echo.

cd smart_parking_app

echo Проверка зависимостей Flutter...
call flutter pub get

echo.
echo Запуск приложения в Chrome...
echo (Первый запуск может занять 1-2 минуты)
echo.
echo После запуска откроется Chrome с приложением
echo API сервер должен быть запущен: python api_server.py
echo.

REM Запуск в Chrome
flutter run -d chrome

