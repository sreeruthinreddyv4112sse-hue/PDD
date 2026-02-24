# NeuroFocus Release Deployment Guide

To deploy **NeuroFocus** to the Google Play Store, you need to generate a signed Release APK or App Bundle (AAB). Since the Flutter SDK is required for this build process, please follow these steps on your local machine:

## 1. Prerequisites
- **Flutter SDK**: Installed and added to your PATH.
- **Android Studio**: For the Android build tools and SDK.

## 2. Generate a Key Store (If you don't have one)
Open your terminal and run the following command to create a production signing key:
```bash
keytool -genkey -v -keystore neurofocus-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias neurofocus
```
*Keep this file (`neurofocus-release.jks`) safe! You will need it for every update.*

## 3. Configure Signing in `android/key.properties`
Create a file at `neuro_focus/android/key.properties` with the following content:
```properties
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=neurofocus
storeFile=<path-to-your-keystore-file>
```

## 4. Build the Release APK
Run the following command in the `neuro_focus` project root:
```bash
flutter build apk --release
```
Your production-ready APK will be located at:
`build/app/outputs/flutter-apk/app-release.apk`

## 5. Build for Play Store (App Bundle)
Google Play now prefers **App Bundles (.aab)** for better optimization:
```bash
flutter build appbundle --release
```
Location: `build/app/outputs/bundle/release/app-release.aab`

## 6. Play Store Checklist
1. **Google Play Console**: Create a new app entry.
2. **Store Listing**: Use the high-res icon and screenshots.
3. **App Content**: Fill out the Privacy Policy (mention local AI processing).
4. **Upload**: Drag the `.aab` file into the "Internal Testing" or "Production" track.

---
*Note: I have already configured your `build.gradle` and `AndroidManifest.xml` with the necessary permissions and optimization settings.*
