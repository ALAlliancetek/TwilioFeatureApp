# Flutter Twilio Video + Voice Calling Application
# AI Coding Instructions for GitHub Copilot
# Target IDE: Android Studio
# Platforms: Android + iOS
# Architecture: Production Grade

---

## Project Overview

Build a production-grade Flutter application for:

- 1-to-1 Video Calling
- Group Video Calling
- 1-to-1 Voice Calling
- Incoming Call Handling
- Push Notifications
- Call History
- Mute / Unmute
- Camera Switch
- Speaker Control
- Call Timer
- Network Reconnection Handling
- Secure Authentication
- Real-time Call Status

The application must support:

- Android
- iOS

Use clean architecture with scalable folder structure.

---

# Mandatory Technology Stack

## Frontend

- Flutter (latest stable)
- Dart
- Android Studio

## Calling SDK

Use only official Twilio SDKs:

- twilio_programmable_video
- twilio_voice
- firebase_messaging

DO NOT use Agora, Jitsi, WebRTC custom implementation, or unofficial plugins.

---

# State Management

Use ONLY:

- Riverpod

DO NOT use:

- GetX
- Provider
- Bloc
- MobX

---

# Architecture Rules

Follow Clean Architecture strictly.

Project structure:

lib/
├── core/
├── config/
├── services/
├── features/
│   ├── auth/
│   ├── video_call/
│   ├── voice_call/
│   ├── notification/
│   ├── dashboard/
│   └── settings/
├── shared/
├── models/
├── repositories/
├── providers/
├── utils/
└── main.dart

Each feature must contain:

- data/
- domain/
- presentation/

---

# Code Quality Rules

## Mandatory

- Null safety enabled
- Production-grade code only
- Use latest stable APIs
- Follow SOLID principles
- Follow DRY principles
- Reusable widgets only
- Modular architecture
- Proper exception handling
- Proper logging
- Proper async handling
- Avoid duplicated code
- Use extensions where appropriate

---

# API Rules

## IMPORTANT

ALL APIs MUST use:

- JSON parsing only
- Dart model classes only
- json_serializable package

DO NOT use:

- XML parsing
- dynamic map parsing everywhere
- hardcoded JSON access

Required:

- fromJson()
- toJson()

Use:

```dart
@JsonSerializable()
class UserModel