# Together — Android + Web Messaging App (Starter)

This is a Flutter starter project for **Together**. It includes email/password sign-in, account creation, a user directory, and one-to-one text chat backed by Firebase Authentication and Cloud Firestore.

> Important: This is a starter source project, not a finished published service. It will not connect to Firebase until you create your own Firebase project and run FlutterFire configuration. Do not publish it before reviewing security rules and testing.

## Requirements
- Windows 10/11
- Flutter SDK (stable)
- Android Studio (Android SDK + platform tools)
- VS Code with Flutter and Dart extensions
- Google Chrome (web testing)
- A Google account for Firebase

## 1. Open the project
1. Extract the ZIP to a simple path, e.g. `D:\Projects\Together`.
2. Open VS Code → File → Open Folder → select `Together`.
3. Open Terminal → New Terminal.

## 2. Generate platform folders and install dependencies
Run these commands in the project terminal:

```bash
flutter create . --platforms=android,web
flutter pub get
```

If Flutter asks to overwrite files, keep the existing `lib` and `web/index.html` files. The command generates the Android and web platform scaffolding.

## 3. Configure Firebase
1. Open https://console.firebase.google.com/ and create a project named `Together`.
2. In Build → Authentication → Get started → Sign-in method, enable **Email/Password**.
3. In Build → Firestore Database, create a database. For initial setup, choose a suitable region close to your expected users. Do not leave production data in test mode.
4. Install Node.js LTS from https://nodejs.org/ (needed for Firebase CLI tooling).
5. In a terminal, install Firebase CLI:

```bash
npm install -g firebase-tools
firebase login
```

6. Activate FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
```

7. From the Together project folder run:

```bash
flutterfire configure
```

Choose your Firebase project and Android + Web platforms. FlutterFire generates `lib/firebase_options.dart` with your real app configuration, replacing the placeholder in this ZIP.

## 4. Deploy Firestore rules
In Firebase Console → Firestore Database → Rules, paste the contents of `firestore.rules` and Publish. Review these rules before production. The starter rules are intentionally simple and should be strengthened (including validation of chat membership and allowed fields) before public launch.

For Firebase Storage, create/enable Storage, then review and publish `storage.rules`. The current app starter does not yet implement image upload; this is a future feature.

## 5. Run on Android
- Enable Developer options and USB debugging on your Android phone.
- Connect the phone with USB and accept the debugging prompt.
- Run:

```bash
flutter devices
flutter run -d <device-id>
```

Or choose your phone from the device selector in VS Code and press F5.

## 6. Run on Web

```bash
flutter run -d chrome
```

## 7. Build release files

Android APK:

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

Web build:

```bash
flutter build web --release
```

Output: `build/web/`. Deploy this folder using Firebase Hosting after setting up the Firebase CLI project.

## Current features
- Email/password registration and login
- Firebase Auth session gate
- User profile record (name and email)
- Basic user directory
- One-to-one text chat with live Firestore stream
- Android and Web target configuration

## Not included yet
- Password reset and email verification UI
- Profile editing / profile photo upload
- Image and file messages
- Push notifications
- Online / last-seen presence (requires a carefully designed presence implementation)
- Read receipts, typing indicators, group chats, blocking/reporting
- Production-grade abuse prevention, rate limits, moderation and hardened database rules

## Privacy and security notes
- Never share Firebase service-account private keys or passwords.
- Firebase client configuration is not a server secret; Firestore and Storage security rules are what protect user data.
- Do not use broad public read/write rules in a real app.
- Before launch, add email verification, password reset, user blocking/reporting, abuse controls, privacy policy, terms, data deletion flow, and security-rule tests.
