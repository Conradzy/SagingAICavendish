# SagingAICavendish

SagingAI — a mobile application for Cavendish banana **disease detection**, **fruit defect detection**, and **ripeness classification**.

Built with Flutter, on-device TFLite models, and Firebase (Auth, Firestore, Storage).

## Features

- Leaf & fruit disease / defect scanning (MobileNetV2)
- Ripeness classification (EfficientNetB0)
- In-app camera with square crop guide
- Google & email sign-in
- Per-account scan history

## Getting started

```bash
flutter pub get
flutter run
```

Release APK:

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Firebase

Configure `android/app/google-services.json` and deploy rules:

```bash
firebase deploy --only firestore:rules,storage
```
