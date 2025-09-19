#!/bin/bash

# Скрипт для сборки iOS части KMP приложения
# Использование: ./scripts/build-ios.sh [debug|release]

set -e

BUILD_TYPE=${1:-debug}
PROJECT_ROOT=$(cd "$(dirname "$0")/.." && pwd)

echo "🚀 Начинаем сборку iOS приложения..."
echo "📁 Корень проекта: $PROJECT_ROOT"
echo "🔧 Тип сборки: $BUILD_TYPE"

# Проверяем, что мы на macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ Ошибка: iOS можно собирать только на macOS"
    exit 1
fi

# Проверяем наличие Xcode
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ Ошибка: Xcode не установлен"
    exit 1
fi

# Переходим в корень проекта
cd "$PROJECT_ROOT"

# Делаем gradlew исполняемым
chmod +x ./gradlew

echo "📦 Собираем shared framework..."
if [[ "$BUILD_TYPE" == "release" ]]; then
    ./gradlew :shared:assembleSharedReleaseXCFramework
else
    ./gradlew :shared:assembleSharedDebugXCFramework
fi

echo "📱 Собираем iOS приложение..."
cd iosApp

# Определяем конфигурацию для Xcode
if [[ "$BUILD_TYPE" == "release" ]]; then
    XCODE_CONFIG="Release"
else
    XCODE_CONFIG="Debug"
fi

# Собираем для симулятора
echo "🔨 Сборка для iOS Simulator..."
xcodebuild -project iosApp.xcodeproj \
           -scheme iosApp \
           -destination 'platform=iOS Simulator,name=iPhone 15' \
           -configuration "$XCODE_CONFIG" \
           build

echo "✅ Сборка завершена успешно!"
echo "📍 Результаты сборки находятся в iosApp/build/"

# Опционально: запуск в симуляторе
read -p "🤔 Запустить приложение в симуляторе? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🚀 Запускаем приложение в симуляторе..."
    xcrun simctl boot "iPhone 15" 2>/dev/null || true
    xcodebuild -project iosApp.xcodeproj \
               -scheme iosApp \
               -destination 'platform=iOS Simulator,name=iPhone 15' \
               -configuration "$XCODE_CONFIG" \
               run
fi
