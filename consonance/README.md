# Consonance

Мобильное приложение для пар: помогает лучше понимать друг друга, находить общие интересы и бережно проходить конфликты.

## Что внутри

- **О себе с ИИ** — четыре вопроса о ценностях, чувствах, потребностях и опыте; ИИ собирает историю от первого лица.
- **Общие темы** — создание темы, категория, контекст, выбор даты и времени, подтверждение обоими партнёрами.
- **Общая основа** — обе истории и выбранная тема в одном пространстве.
- **Рефлексия** — каждый партнёр размышляет отдельно, может попросить у ИИ черновик, найти информацию и дополнить историю «О себе».
- **Совместный ИИ-анализ** — точки созвучия, причины разногласий, варианты решения и вопросы для разговора.
- **Живой разговор** — таймер, очередь говорящего, заметки, выбор решения и подтверждение обоими.
- **История договорённостей** — сохранение итогов, точка сверки и завершение с заметкой о том, что сработало.

ИИ-помощник работает локально: анализирует истории, рефлексии и прошлые договорённости без отправки данных в интернет. Данные хранятся на устройстве через `shared_preferences`.

## Запуск

```bash
cd consonance
flutter pub get
flutter run
```

Для веб-превью:

```bash
flutter run -d chrome
```

## Проверка

```bash
flutter analyze
flutter test
flutter build web --release
```

## APK без Android Studio

В репозитории настроен workflow `.github/workflows/android.yml`: он собирает APK в GitHub Actions и публикует его в Releases.

1. Отправьте изменения в ветку `main`.
2. Откройте вкладку **Actions → Android APK** и дождитесь зелёной сборки.
3. Скачайте `Consonance-android.apk`:
   - в **Releases** с тегом `android-latest` — прямой файл для телефона;
   - или в артефактах сборки **Consonance-android-apk**.
4. Откройте APK на Android-телефоне и разрешите установку из этого источника.

Ручной запуск: **Actions → Android APK → Run workflow**. Локально Android SDK и Android Studio не нужны.

## iPhone и Mac

В репозитории есть workflow `.github/workflows/apple.yml`:

- **Mac** — собирает `Consonance.app`, упаковывает в `Consonance-macos.zip` и публикует в Releases с тегом `macos-latest`. Скачайте архив, распакуйте и откройте приложение. Если Gatekeeper предупреждает о разработчике: правый клик → «Открыть».
- **iPhone** — собирает неподписанный `Consonance-ios-unsigned.ipa` и публикует в Releases с тегом `ios-latest`. Apple не даёт устанавливать IPA без подписи, поэтому варианты такие:
  1. На Mac с Xcode: открыть `consonance/ios/Runner.xcworkspace`, выбрать свою команду Apple ID в Signing & Capabilities и запустить на подключённом iPhone.
  2. Подписать `Consonance-ios-unsigned.ipa` через Sideloadly или AltStore с помощью Apple ID.
  3. Для полноценной подписи в CI нужны сертификат и provisioning profile платного Apple Developer Account.

iOS-приложение нельзя просто открыть двойным кликом на Mac: на Mac запускается отдельная macOS-сборка `Consonance.app`. iOS-сборку на Mac можно смотреть только в iOS Simulator или через Xcode-схему «My Mac (Designed for iPad)».

## Структура

```text
lib/
├── main.dart
├── models.dart
├── ai.dart
├── demo.dart
├── store.dart
├── ui.dart
└── screens/
    ├── welcome.dart
    ├── home.dart
    ├── profile.dart
    ├── topics.dart
    ├── workspace.dart
    ├── reflection.dart
    ├── analysis.dart
    ├── talk.dart
    ├── history.dart
    └── us.dart
```

Дизайн: тёплый бежевый фон, полупрозрачные стеклянные карточки с размытием, крупные скругления, тёмные кнопки, плавные переходы и минимум текста. На iOS используется нативный переход `CupertinoPageTransitionsBuilder`, на Android и вебе — плавный fade/slide.
