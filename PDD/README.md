# NeuroFocus – AI-Based Cognitive Fatigue & Study Optimization App

NeuroFocus is a production-ready mobile application designed to optimize study sessions by monitoring student fatigue in real-time. Using facial landmark analysis, it detects signs of tiredness and suggests adaptive breaks.

## Features
- **Real-Time Fatigue Detection**: 20+ FPS processing using MediaPipe Face Mesh.
- **Smart Study Timer**: Adaptive Pomodoro that adjusts based on focus levels.
- **Privacy First**: Local on-device processing. No cloud uploads.
- **Analytics**: Beautiful charts to track weekly productivity trends.
- **Aesthetic UI**: Clean academic theme with Dark Mode support.

## Technical Stack
- **Frontend**: Flutter (Dart)
- **AI Engine**: Google ML Kit (Face Mesh) / MediaPipe
- **Local Database**: SQLite (Sqflite)
- **State Management**: Provider

## Installation & Setup

### Prerequisites
- Flutter SDK (>= 3.0.0)
- Android Studio / CocoaPods (for iOS)
- Physical Device (recommended for camera features)

### Running the App
1. Clone the repository.
2. Navigate to the project folder:
   ```bash
   cd neuro_focus
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run on a connected device:
   ```bash
   flutter run
   ```

## AI Logic Details
- **Eye Aspect Ratio (EAR)**: Monitors blink rate and prolonged eye closure.
- **Head Pose Estimation**: Detects head drooping (pitch) and side-distractions (yaw).
- **Fatigue Score (0-100)**: A dynamic scoring system that influences break recommendations.

## Deployment to Play Store
1. Update `pubspec.yaml` version and build number.
2. Configure `android/app/build.gradle` (signingConfigs, buildTypes).
3. Create an upload keystore.
4. Run the build command:
   ```bash
   flutter build apk --release
   ```
5. Upload the AAB/APK to Google Play Console.

## Privacy Policy
NeuroFocus processes all video data locally. We do not collect or store facial images. Only anonymous session statistics (duration, average fatigue score) are stored in the local SQLite database.

## Author
Developed with ❤️ by the NeuroFocus Team.
