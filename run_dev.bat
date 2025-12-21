@echo off
REM Запуск Flutter приложения с отключенной проверкой CORS для разработки
REM Используется только для локальной разработки!

echo Starting Flutter app with CORS disabled for development...
echo WARNING: This disables web security - use only for development!

flutter run -d chrome --web-browser-flag="--disable-web-security" --web-browser-flag="--user-data-dir=C:/temp/chrome_dev"


