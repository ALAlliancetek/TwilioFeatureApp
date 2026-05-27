# 🚀 Complete Setup Guide — Twilio Feature App

This guide walks you through **every step** needed to get the app running end-to-end on Android and iOS.

---

## STEP 1 — Prerequisites

### 1.1 Install Required Tools

| Tool | Version | Download |
|------|---------|----------|
| Flutter SDK | ≥ 3.3.0 | https://docs.flutter.dev/get-started/install |
| Android Studio | Latest | https://developer.android.com/studio |
| Xcode (macOS only) | ≥ 14 | Mac App Store |
| Node.js | ≥ 18 LTS | https://nodejs.org |
| Firebase CLI | Latest | `npm install -g firebase-tools` |
| Java JDK | 17 | https://adoptium.net |

### 1.2 Verify Flutter Installation
```bash
flutter doctor
# All checkmarks should be green before proceeding
```

---

## STEP 2 — Firebase Project Setup

### 2.1 Create a Firebase Project

1. Go to https://console.firebase.google.com
2. Click **"Add project"**
3. Name it: `twilio-feature-app`
4. Enable **Google Analytics** → Continue
5. Choose your Analytics account → **Create project**

### 2.2 Add Android App to Firebase

1. In Firebase Console → **Project Overview** → click **Android icon** (Add app)
2. Fill in:
   - **Android package name:** `com.twilio.featureapp`
   - **App nickname:** `Twilio Feature App (Android)`
   - **Debug signing certificate SHA-1:** Run this to get it:
     ```bash
     # Windows
     keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
     
     # macOS / Linux
     keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
     ```
     Copy the **SHA-1** value and paste it
3. Click **Register app**
4. Download **`google-services.json`**
5. Place it at:
   ```
   android/app/google-services.json
   ```
6. **Skip** the gradle steps (already configured in the project) → Next → Continue to Console

### 2.3 Add iOS App to Firebase

1. In Firebase Console → **Project Overview** → click **iOS icon** (Add app)
2. Fill in:
   - **iOS bundle ID:** `com.twilio.featureapp`
   - **App nickname:** `Twilio Feature App (iOS)`
3. Click **Register app**
4. Download **`GoogleService-Info.plist`**
5. Open Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```
6. In Xcode, right-click **Runner** folder → **"Add Files to Runner"**
7. Select the downloaded `GoogleService-Info.plist`
8. ✅ Make sure **"Copy items if needed"** is checked → Add

### 2.4 Enable Firebase Services

In Firebase Console for your project:

#### Cloud Messaging (FCM)
1. Left sidebar → **Messaging** → Get started
2. No extra config needed — already handled by `firebase_messaging` package

#### Crashlytics
1. Left sidebar → **Crashlytics** → Get started
2. Follow prompts → Select your apps

#### Analytics
1. Left sidebar → **Analytics** → Already enabled if you chose it during project creation

---

## STEP 3 — Twilio Account Setup

### 3.1 Create Twilio Account
1. Go to https://www.twilio.com/try-twilio
2. Sign up with your email
3. Verify your phone number

### 3.2 Get Account Credentials

1. Go to https://console.twilio.com
2. Find on the main dashboard:
   - **Account SID** → starts with `AC...`
   - **Auth Token** → click the eye icon to reveal

### 3.3 Create an API Key (for Video Token generation)

1. Console → **Account** → **API Keys & Tokens** → **Create API Key**
2. Type: **Standard**
3. Friendly Name: `twilio-feature-app`
4. Click **Create API Key**
5. Save:
   - **SID** (starts with `SK...`) → this is your `TWILIO_API_KEY`
   - **Secret** → copy immediately, shown only once → this is your `TWILIO_API_SECRET`

### 3.4 Create Push Credential (for Voice Push Notifications)

#### For Android (FCM):
1. Go to Firebase Console → **Project Settings** → **Cloud Messaging** tab
2. Under **"Cloud Messaging API (Legacy)"** → Enable it (if not already)
3. Copy the **Server key**
4. In Twilio Console → **Voice** → **Push Credentials** → **Create new credential**
5. Type: **FCM**, paste the Server Key → Save
6. Copy the **Credential SID** (starts with `CR...`) → this is `TWILIO_PUSH_CREDENTIAL_SID`

#### For iOS (APN):
1. You need an Apple Developer account (https://developer.apple.com)
2. Go to **Certificates, Identifiers & Profiles** → **Keys** → **+**
3. Enable **Apple Push Notifications service (APNs)** → Continue → Register
4. Download the `.p8` file → note the **Key ID** and your **Team ID**
5. In Twilio Console → **Voice** → **Push Credentials** → **Create new credential**
6. Type: **APN**, upload the `.p8` file, enter Key ID and Team ID → Save

---

## STEP 4 — Environment Configuration

### 4.1 Edit the `.env` file

Open `D:\Projects\POC\AI Tool\twillio_services\.env` and fill in all values:

```env
# Application Environment
APP_ENV=development
APP_NAME=Twilio Feature App
APP_BASE_URL=https://your-backend-api.com/v1

# Twilio Credentials (from Step 3)
TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_AUTH_TOKEN=your_auth_token_here
TWILIO_API_KEY=SKxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_API_SECRET=your_api_secret_here
TWILIO_PUSH_CREDENTIAL_SID=CRxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx

# Firebase
FIREBASE_PROJECT_ID=twilio-feature-app

# Feature Flags
ENABLE_ANALYTICS=true
ENABLE_CRASHLYTICS=true
```

> ⚠️ **NEVER commit `.env` to Git with real credentials.** Add `.env` to `.gitignore`.

### 4.2 Add .env to .gitignore

Open `.gitignore` and add:
```
.env
*.env
google-services.json
GoogleService-Info.plist
```

---

## STEP 5 — Backend API Server Setup

The app calls your own backend to generate Twilio access tokens (never expose Twilio secrets in the app).

### 5.1 Required API Endpoints

Your backend must implement these endpoints (matching `lib/core/constants/api_endpoints.dart`):

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/login` | Login with email/password |
| POST | `/auth/register` | Register new account |
| POST | `/auth/logout` | Logout |
| POST | `/auth/refresh` | Refresh access token |
| POST | `/twilio/video-token` | Generate Twilio Video JWT |
| POST | `/twilio/voice-token` | Generate Twilio Voice JWT |
| GET | `/calls/history` | Get call history |
| GET | `/users/profile` | Get user profile |
| POST | `/notifications/register` | Register FCM token |
| POST | `/notifications/unregister` | Unregister FCM token |

### 5.2 Video Token Generation (Node.js example)

```javascript
// POST /twilio/voice-token
const AccessToken = require('twilio').jwt.AccessToken;
const VideoGrant = AccessToken.VideoGrant;

app.post('/twilio/video-token', authenticateUser, (req, res) => {
  const { room_name, identity } = req.body;
  
  const token = new AccessToken(
    process.env.TWILIO_ACCOUNT_SID,
    process.env.TWILIO_API_KEY,
    process.env.TWILIO_API_SECRET,
    { identity }
  );

  token.addGrant(new VideoGrant({ room: room_name }));

  res.json({ token: token.toJwt() });
});
```

### 5.3 Voice Token Generation (Node.js example)

```javascript
// POST /twilio/voice-token
const AccessToken = require('twilio').jwt.AccessToken;
const VoiceGrant = AccessToken.VoiceGrant;

app.post('/twilio/voice-token', authenticateUser, (req, res) => {
  const { identity } = req.body;

  const token = new AccessToken(
    process.env.TWILIO_ACCOUNT_SID,
    process.env.TWILIO_API_KEY,
    process.env.TWILIO_API_SECRET,
    { identity }
  );

  token.addGrant(new VoiceGrant({
    outgoingApplicationSid: process.env.TWILIO_TWIML_APP_SID,
    pushCredentialSid: process.env.TWILIO_PUSH_CREDENTIAL_SID,
    incomingAllow: true,
  }));

  res.json({ token: token.toJwt() });
});
```

---

## STEP 6 — Android Platform Configuration

### 6.1 Update Application ID (already done)

Verify `android/app/build.gradle.kts`:
```kotlin
defaultConfig {
    applicationId = "com.twilio.featureapp"
    minSdk = 23
    multiDexEnabled = true
    ...
}
```

### 6.2 Update App Label

In `android/app/src/main/AndroidManifest.xml`, change:
```xml
android:label="twilio_feature_app"
```
to:
```xml
android:label="Twilio Feature App"
```

### 6.3 Add FCM Service for Background Calls

Add this inside the `<application>` tag in `AndroidManifest.xml`:
```xml
<!-- Firebase Messaging -->
<service
    android:name="com.google.firebase.messaging.FirebaseMessagingService"
    android:exported="false">
    <intent-filter>
        <action android:name="com.google.firebase.MESSAGING_EVENT"/>
    </intent-filter>
</service>

<!-- Required for Twilio Voice incoming calls -->
<service
    android:name="com.twilio.voice.fcm.VoiceFirebaseMessagingService"
    android:stopWithTask="false">
    <intent-filter>
        <action android:name="com.google.firebase.MESSAGING_EVENT"/>
    </intent-filter>
</service>
```

### 6.4 Add Release Signing (for Production)

1. Generate a keystore:
   ```bash
   keytool -genkey -v -keystore android/app/release.keystore ^
     -alias twilio_feature_app ^
     -keyalg RSA -keysize 2048 -validity 10000
   ```
2. Create `android/key.properties`:
   ```properties
   storePassword=your_store_password
   keyPassword=your_key_password
   keyAlias=twilio_feature_app
   storeFile=release.keystore
   ```
3. Add `android/key.properties` to `.gitignore`
4. Update `android/app/build.gradle.kts` to use the keystore for release builds

---

## STEP 7 — iOS Platform Configuration

### 7.1 Set Bundle Identifier in Xcode

```bash
open ios/Runner.xcworkspace
```

1. Click **Runner** in the left panel → **Runner** target → **General** tab
2. **Bundle Identifier:** `com.twilio.featureapp`
3. **Deployment Target:** Set to `13.0`

### 7.2 Enable Push Notifications Capability

In Xcode:
1. **Runner** target → **Signing & Capabilities** tab
2. Click **"+ Capability"**
3. Add **Push Notifications**
4. Add **Background Modes**
5. Check: ☑ Audio, AirPlay, and Picture in Picture
6. Check: ☑ Voice over IP
7. Check: ☑ Background fetch
8. Check: ☑ Remote notifications

### 7.3 Enable CallKit (for native incoming call UI)

In Xcode:
1. **Runner** target → **Signing & Capabilities**
2. Add **App Groups** capability (needed by Twilio Voice)

### 7.4 Set iOS Minimum Deployment Target

In `ios/Podfile`, update the first line:
```ruby
platform :ios, '13.0'
```

Then run:
```bash
cd ios
pod install
cd ..
```

---

## STEP 8 — Install & Generate Code

```bash
# Install all Flutter packages
flutter pub get

# Generate JSON serialization + Riverpod code
dart run build_runner build --delete-conflicting-outputs
```

---

## STEP 9 — Add Inter Font (Optional but Recommended)

### Option A — Download font files manually:
1. Go to https://fonts.google.com/specimen/Inter
2. Download the family
3. Copy these files into `assets/fonts/`:
   - `Inter-Regular.ttf`
   - `Inter-Medium.ttf`
   - `Inter-SemiBold.ttf`
   - `Inter-Bold.ttf`
4. Uncomment the fonts section in `pubspec.yaml`:
   ```yaml
   fonts:
     - family: Inter
       fonts:
         - asset: assets/fonts/Inter-Regular.ttf
         - asset: assets/fonts/Inter-Medium.ttf
           weight: 500
         - asset: assets/fonts/Inter-SemiBold.ttf
           weight: 600
         - asset: assets/fonts/Inter-Bold.ttf
           weight: 700
   ```
5. In `lib/shared/themes/app_theme.dart`, change:
   ```dart
   static const String? _fontFamily = null;
   // to:
   static const String? _fontFamily = 'Inter';
   ```

### Option B — Use google_fonts package (no file downloads):
```bash
flutter pub add google_fonts
```
Then in `app_theme.dart`:
```dart
import 'package:google_fonts/google_fonts.dart';

// Replace _buildTextTheme calls with:
textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
```

---

## STEP 10 — Run the Application

### Development (default)
```bash
flutter run -t lib/flavors/main_development.dart
```

### Staging
```bash
flutter run -t lib/flavors/main_staging.dart
```

### Production (release)
```bash
# Android
flutter run --release -t lib/flavors/main_production.dart

# iOS (requires physical device and signing)
flutter run --release -t lib/flavors/main_production.dart -d <your_device_id>
```

### Run on specific device
```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device_id> -t lib/flavors/main_development.dart
```

---

## STEP 11 — Build for Distribution

### Android APK
```bash
flutter build apk --release -t lib/flavors/main_production.dart
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (Play Store)
```bash
flutter build appbundle --release -t lib/flavors/main_production.dart
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS IPA (requires macOS + Xcode)
```bash
flutter build ipa --release -t lib/flavors/main_production.dart
# Output: build/ios/ipa/
```

---

## STEP 12 — Testing Video & Voice Calls

### 12.1 Test Video Call (Two devices / simulators)

1. Start your backend server
2. Login on **Device A** → tap **"Video Call"** on dashboard
3. Your backend generates a token for `room_name=test-room`
4. Login on **Device B** → join the same room
5. You should see each other's video feed

### 12.2 Test Voice Call

1. Configure a **TwiML App** in Twilio Console:
   - Console → **Voice** → **TwiML Apps** → Create new
   - **Voice Request URL:** `https://your-backend.com/twilio/voice`
   - Save the **TwiML App SID**
2. Add to your backend `.env`: `TWILIO_TWIML_APP_SID=APxxxx...`
3. From the app → tap **"Voice Call"** → enter a Twilio number or client identity

### 12.3 Test Incoming Push Call

1. Register device FCM token via the app (happens automatically on login)
2. From another device or Twilio Console → call your registered identity
3. You should receive a push notification → tap to answer

---

## STEP 13 — Environment-Specific `.env` Files

For different environments, create separate env files:

```bash
.env              # Development (default)
.env.staging      # Staging
.env.production   # Production
```

Update `lib/config/app_config.dart` to load the correct file:

```dart
static Future<void> initialize({AppFlavor flavor = AppFlavor.development}) async {
  _flavor = flavor;
  final envFile = switch (flavor) {
    AppFlavor.development => '.env',
    AppFlavor.staging => '.env.staging',
    AppFlavor.production => '.env.production',
  };
  await dotenv.load(fileName: envFile);
}
```

---

## STEP 14 — Common Troubleshooting

### ❌ `google-services.json not found`
→ Download from Firebase Console and place at `android/app/google-services.json`

### ❌ `GoogleService-Info.plist not found`
→ Add via Xcode (NOT just copying the file) — see Step 2.3

### ❌ `minSdkVersion must be ≥ 23`
→ Already set in `android/app/build.gradle.kts`. If you see this, do `flutter clean && flutter pub get`

### ❌ `No camera found`
→ Camera permissions not granted at runtime. Call `PermissionHandlerUtil.requestCameraAndMicrophone()` before connecting to a video room

### ❌ `Twilio token expired`
→ Tokens expire in 1 hour by default. Add token refresh logic in `_AuthInterceptor.onError` in `dio_client.dart`

### ❌ `pod install fails`
→ Run:
```bash
cd ios
sudo gem install cocoapods
pod repo update
pod install
```

### ❌ `Flutter analyze shows errors after adding new code`
→ Run build_runner again:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### ❌ iOS build fails with signing error
→ In Xcode → Signing & Capabilities → select your Team, enable "Automatically manage signing"

---

## STEP 15 — Monitoring & Observability

### Firebase Crashlytics
- Crash reports appear automatically at: https://console.firebase.google.com → Crashlytics
- Enabled when `ENABLE_CRASHLYTICS=true` in `.env` and running in non-debug mode

### Firebase Analytics
- Events appear at: https://console.firebase.google.com → Analytics
- Enabled when `ENABLE_ANALYTICS=true` in `.env`

### App Logs (debug mode)
- Logs visible via `AppLogger` using **Talker** — shake device or add `TalkerScreen` widget:
  ```dart
  // Add to settings page or debug drawer:
  TalkerScreen(talker: AppLogger.talker)
  ```

---

## Quick Reference Checklist

```
[ ] Flutter doctor shows all green
[ ] Firebase project created
[ ] google-services.json placed at android/app/
[ ] GoogleService-Info.plist added in Xcode
[ ] FCM + Crashlytics enabled in Firebase Console
[ ] Twilio account created
[ ] Twilio Account SID + Auth Token copied
[ ] Twilio API Key + Secret created
[ ] Twilio Push Credential SID created
[ ] .env file filled with all real credentials
[ ] Backend API deployed with all required endpoints
[ ] Android: Bundle ID = com.twilio.featureapp
[ ] iOS: Bundle ID = com.twilio.featureapp in Xcode
[ ] iOS: Deployment target = 13.0 in Xcode
[ ] iOS: Push Notifications capability added
[ ] iOS: Background Modes (audio, voip, remote-notification) added
[ ] flutter pub get succeeded
[ ] dart run build_runner build succeeded
[ ] flutter run works on a device
```

