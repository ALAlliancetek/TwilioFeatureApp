# Twilio Feature App

A production-grade Flutter application for **Video Calling**, **Voice Calling**, and **Push Notifications** built with Twilio SDKs, Clean Architecture, and Riverpod.

---

## 🏗 Architecture

This project follows **Clean Architecture** with feature-based modular structure:

```
lib/
├── app.dart                     # MaterialApp root
├── main.dart                    # App entry point (flavor-aware)
├── flavors/                     # Per-flavor entry points
│   ├── main_development.dart
│   ├── main_staging.dart
│   └── main_production.dart
├── core/
│   ├── constants/               # App, API, storage constants
│   ├── errors/                  # Exceptions, failures, error handler
│   ├── extensions/              # Dart/Flutter extensions
│   └── utils/                  # AppLogger (Logger + Talker)
├── config/
│   ├── app_config.dart          # Env-based configuration
│   └── router/                  # go_router setup + routes
├── services/
│   ├── network/                 # Dio client with auth interceptor
│   ├── firebase_service.dart    # FCM initialization
│   ├── twilio_video_service.dart
│   ├── twilio_voice_service.dart
│   └── secure_storage_service.dart
├── features/
│   ├── auth/                    # Login, Register, Auth state
│   ├── video_call/              # Video call UI + Twilio Video
│   ├── voice_call/              # Voice call UI + Twilio Voice
│   ├── notification/            # FCM token registration
│   ├── dashboard/               # Home screen
│   └── settings/                # Theme + account settings
├── models/                      # @JsonSerializable Dart models
├── providers/                   # Shared Riverpod providers (theme, etc.)
├── shared/
│   ├── themes/                  # Material 3 light + dark themes
│   └── widgets/                 # Reusable widgets
└── utils/                       # Permission handler, formatters
```

---

## 🚀 Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter (latest stable) |
| State Management | Riverpod 2 |
| Navigation | go_router |
| Networking | Dio + interceptors |
| Video Calling | twilio_programmable_video |
| Voice Calling | twilio_voice |
| Push Notifications | Firebase Messaging |
| Secure Storage | flutter_secure_storage |
| Logging | Logger + Talker |
| JSON | json_serializable |
| Theme | Material 3 |

---

## ⚙️ Setup

### 1. Clone & Install

```bash
git clone <repo-url>
cd twilio_feature_app
flutter pub get
```

### 2. Configure Environment

Copy `.env` and fill in your credentials:

```env
APP_ENV=development
APP_BASE_URL=https://api.yourbackend.com/v1
TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_AUTH_TOKEN=your_auth_token
TWILIO_API_KEY=SKxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_API_SECRET=your_api_secret
TWILIO_PUSH_CREDENTIAL_SID=CRxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
ENABLE_ANALYTICS=true
ENABLE_CRASHLYTICS=true
```

### 3. Firebase Setup

- Download `google-services.json` → `android/app/`
- Download `GoogleService-Info.plist` → `ios/Runner/`

### 4. Code Generation

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 🏃 Running by Flavor

```bash
# Development
flutter run -t lib/flavors/main_development.dart

# Staging
flutter run -t lib/flavors/main_staging.dart

# Production
flutter run --release -t lib/flavors/main_production.dart
```

---

## 📱 Features

- ✅ 1-to-1 Video Calling (Twilio Programmable Video)
- ✅ Group Video Calling
- ✅ 1-to-1 Voice Calling (Twilio Voice)
- ✅ Incoming Call Handling via Push Notification
- ✅ Mute / Unmute audio
- ✅ Camera On/Off + Front/Back switch
- ✅ Speaker toggle
- ✅ Call Timer
- ✅ Network Reconnection Handling
- ✅ Secure Token Storage
- ✅ Firebase Crashlytics + Analytics
- ✅ Dark Mode support
- ✅ Material 3 Design System

---

## 🔐 Security

- Tokens stored in `flutter_secure_storage` (Android Keystore / iOS Keychain)
- Auth interceptor automatically attaches Bearer token to all API requests
- Token refresh logic hookpoint in `_AuthInterceptor.onError`

---

## 🧪 Testing

```bash
flutter test
flutter analyze
```

---

## 📝 Notes

- Add `google-services.json` and `GoogleService-Info.plist` before building — these are gitignored
- Twilio tokens should be generated server-side; never expose API secrets in the app
- Minimum Android SDK: **23** (required by Twilio Video)
- iOS minimum deployment target: **13.0** (required by Twilio Voice)
