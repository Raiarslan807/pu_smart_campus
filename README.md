# PU Pothohar Smart Campus (core build)
Needs the Flutter SDK. In this folder:

    flutter create --platforms=android --project-name pu_smart_campus .
    rm -rf test
    flutter pub get
    flutter run
    flutter build apk --release

APK: build/app/outputs/flutter-apk/app-release.apk
Without Firebase setup the app runs offline, with no login. Data is in lib/data.dart.

## Firebase (free Spark plan)
1. In the Firebase console create a project. Enable Authentication > Email/Password and create a Firestore database.
2. Paste firestore.rules into Firestore > Rules and publish.
3. After `flutter create` above, run:

       npm install -g firebase-tools
       firebase login
       dart pub global activate flutterfire_cli
       flutterfire configure
       flutter run

**Admin:** register in the app, then in the console set `users/<your uid>.role` to `admin`.
If the Android build asks for a higher minSdk, raise it in android/app/build.gradle.kts.

## AI (free tiers)
1. Get a Gemini API key in Google AI Studio.
2. In Cloudflare create a Worker (free plan), paste worker.js, add secrets GEMINI_API_KEY and FIREBASE_WEB_API_KEY.
3. `flutter run --dart-define=AI_URL=https://YOUR.workers.dev` (use the same flag for `flutter build apk --release`).

Without AI_URL the app uses offline replies. **Teacher:** set a user's role to `teacher` in the console.
