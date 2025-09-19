# iOS CI/CD для KMP проекта

## Обзор

Этот документ описывает настройку CI/CD для iOS части Kotlin Multiplatform проекта с использованием GitHub Actions.

## Ограничения

⚠️ **Важно**: iOS приложения можно собирать только на macOS из-за ограничений Apple.

- ✅ **macOS runners** - поддерживают сборку iOS
- ❌ **Ubuntu/Windows runners** - НЕ поддерживают сборку iOS

## Структура CI/CD

### 1. Основной workflow (`.github/workflows/build.yml`)

```yaml
jobs:
  build-android:    # Ubuntu runner - быстро и дешево
  build-ios:        # macOS runner - медленно и дорого
  test-shared:      # Ubuntu runner - тесты общего кода
```

### 2. Release workflow (`.github/workflows/ios-release.yml`)

Для создания production сборок с подписанием.

## Стоимость GitHub Actions

| Runner Type | Стоимость | Использование |
|-------------|-----------|---------------|
| Ubuntu      | 1x        | Android, тесты |
| macOS       | 10x       | iOS сборка |
| Windows     | 2x        | Не используется |

💡 **Совет**: Используйте macOS runners только для iOS, остальное на Ubuntu.

## Локальная разработка

### Требования

- macOS с установленным Xcode
- Java 17+
- Kotlin Multiplatform Mobile plugin

### Команды

```bash
# Сборка shared framework
./gradlew :shared:assembleSharedReleaseXCFramework

# Сборка iOS приложения
cd iosApp
xcodebuild -project iosApp.xcodeproj \
           -scheme iosApp \
           -destination 'platform=iOS Simulator,name=iPhone 15' \
           build

# Или используйте скрипт (только на macOS)
./scripts/build-ios.sh debug
```

## Настройка секретов для подписания

Для production сборок добавьте в GitHub Secrets:

```
IOS_CERTIFICATE_BASE64          # P12 сертификат в base64
IOS_CERTIFICATE_PASSWORD        # Пароль от сертификата
IOS_PROVISIONING_PROFILE_BASE64 # Provisioning profile в base64
APPSTORE_ISSUER_ID              # App Store Connect API
APPSTORE_KEY_ID                 # App Store Connect API
APPSTORE_PRIVATE_KEY            # App Store Connect API
```

## Альтернативы GitHub Actions

Если GitHub Actions слишком дорогие для iOS:

### 1. Bitrise
- Специализируется на мобильной разработке
- Хорошая поддержка iOS
- Бесплатный план для open source

### 2. CircleCI
- Поддержка macOS
- Гибкая конфигурация
- Бесплатные минуты для open source

### 3. Azure DevOps
- Microsoft-hosted macOS agents
- Интеграция с Azure
- Бесплатные минуты для публичных репозиториев

### 4. Self-hosted runners
- Собственный Mac mini/MacBook
- Полный контроль
- Единовременные затраты

## Оптимизация сборки

### 1. Кэширование

```yaml
- name: Cache Gradle
  uses: actions/cache@v3
  with:
    path: |
      ~/.gradle/caches
      ~/.gradle/wrapper
    key: gradle-${{ runner.os }}-${{ hashFiles('**/*.gradle*') }}

- name: Cache Xcode
  uses: actions/cache@v3
  with:
    path: ~/Library/Developer/Xcode/DerivedData
    key: xcode-${{ runner.os }}-${{ hashFiles('iosApp/**') }}
```

### 2. Параллельная сборка

- Android на Ubuntu (быстро)
- iOS на macOS (медленно)
- Тесты на Ubuntu (быстро)

### 3. Условная сборка

```yaml
- name: Build iOS only if iOS files changed
  if: contains(github.event.head_commit.modified, 'iosApp/') || contains(github.event.head_commit.modified, 'shared/')
```

## Мониторинг и отладка

### Логи сборки

- GitHub Actions предоставляет подробные логи
- Xcode логи доступны в artifacts
- Gradle build scans для анализа производительности

### Уведомления

```yaml
- name: Notify Slack on failure
  if: failure()
  uses: 8398a7/action-slack@v3
  with:
    status: failure
    webhook_url: ${{ secrets.SLACK_WEBHOOK }}
```

## Troubleshooting

### Частые проблемы

1. **Xcode version mismatch**
   ```yaml
   - name: Setup Xcode
     uses: maxim-lobanov/setup-xcode@v1
     with:
       xcode-version: '15.0'  # Укажите конкретную версию
   ```

2. **Provisioning profile issues**
   - Проверьте срок действия
   - Убедитесь в правильности Bundle ID

3. **Gradle daemon issues**
   ```bash
   ./gradlew --stop
   ./gradlew clean
   ```

4. **iOS Simulator не найден**
   ```bash
   xcrun simctl list devices
   ```

## Заключение

iOS CI/CD для KMP требует:
- macOS runners (дорого)
- Правильную настройку Xcode
- Управление сертификатами
- Оптимизацию для снижения затрат

Рекомендуется начать с простой сборки и постепенно добавлять функции.
