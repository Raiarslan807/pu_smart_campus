
# PU Pothohar Smart Campus

### A Smart Digital Campus Experience

A Flutter-based mobile and web application designed for the **University of the Punjab, Pothohar Campus, Gujar Khan** as a project of Mobile App Development Course.

PU Pothohar Smart Campus brings campus information, academic resources, student services, and smart study tools together in one convenient platform.

---

## Features

### Campus Information
- Campus overview and general information
- Department details
- Faculty and administration information
- Important campus contacts

### Smart Campus Assistant
- Offline campus information assistant
- Quick answers to campus-related queries
- Basic academic and programming guidance

### Academic Tools
- Semester-wise subject information
- Class timetables
- Study Hub
- Notes summarization
- Important points extraction
- Basic study explanations
- Practice MCQ generation

### Student Services
- Campus Voice for complaints and feedback
- Lost and Found
- Assignment information
- Campus announcements and notifications

### Additional Features
- Attendance information
- Academic calendar and events
- Emergency contacts
- Dark mode

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform development |
| Dart | Application programming |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Shared Preferences | Local preferences |
| Material Design | User interface |
| GitHub Pages | Web hosting |

---

## Supported Platforms

- Android
- Web Browser

---

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Git

### Clone Repository

```bash
git clone https://github.com/Raiarslan807/pu_smart_campus.git
```

### Navigate to Project

```bash
cd pu_smart_campus
```

### Install Dependencies

```bash
flutter pub get
```

### Run Application

```bash
flutter run
```

---

## Build Android APK

```bash
flutter build apk --release
```

**APK Location:**

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Build Web Application

```bash
flutter build web --release --base-href "/pu_smart_campus/"
```

Generated web files:

```text
build/web/
```

---

## Firebase Configuration

Firebase is optional for running the application in supported offline/demo mode.

For cloud-based authentication and database functionality:

1. Create a project in [Firebase Console](https://console.firebase.google.com/).
2. Enable Email/Password Authentication.
3. Create a Cloud Firestore database.
4. Configure Firebase using FlutterFire CLI.
5. Apply the provided `firestore.rules` file.
6. Run the application.

**Note:** Demo and sample data should not be considered official live campus records.

---

## Project Structure

```text
pu_smart_campus/
│
├── assets/
│   ├── logo.png
│   └── campus.jpg
│
├── lib/
│   ├── main.dart
│   ├── data.dart
│   └── screens/
│       ├── auth.dart
│       ├── home.dart
│       ├── campus.dart
│       ├── assistant.dart
│       ├── academics.dart
│       ├── timetable.dart
│       ├── services.dart
│       ├── extras.dart
│       ├── admin.dart
│       └── ai.dart
│
├── android/
├── web/
├── firestore.rules
├── pubspec.yaml
└── README.md
```

---

## Security

- Never commit private credentials or service-account keys.
- Configure appropriate Firestore Security Rules.
- Restrict administrative access to authorized users.
- Protect student information and authentication credentials.

---

## Developer

**Arsalan Ramzan**

GitHub: [@Raiarslan807](https://github.com/Raiarslan807)

Repository: [pu_smart_campus](https://github.com/Raiarslan807/pu_smart_campus)

---

## Disclaimer

This is an independent academic project developed for the University of the Punjab, Pothohar Campus, Gujar Khan.

It is not an official University of the Punjab product unless formally authorized.

---

**PU Pothohar Smart Campus**

*Making Campus Life Smarter and More Accessible.*
