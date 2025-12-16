# Google Sign-In Setup Guide

This guide will help you configure Google Sign-In for your Flutter app on Android and iOS.

## Prerequisites

1. Firebase project with Authentication enabled
2. Google Sign-In enabled in Firebase Console
3. SHA-1 and SHA-256 fingerprints (for Android)
4. iOS Bundle ID and GoogleService-Info.plist (for iOS)

## Android Setup

### 1. Get SHA-1 and SHA-256 Fingerprints

**For Windows:**
```bash
cd android
./gradlew signingReport
```

**For Mac/Linux:**
```bash
cd android
./gradlew signingReport
```

Look for the SHA-1 and SHA-256 values in the output (under `Variant: debug`).

### 2. Add SHA Fingerprints to Firebase

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Go to Project Settings (gear icon)
4. Scroll down to "Your apps" section
5. Select your Android app
6. Click "Add fingerprint"
7. Add both SHA-1 and SHA-256 fingerprints

### 3. Download Updated google-services.json

1. After adding fingerprints, download the updated `google-services.json`
2. Replace the file at `android/app/google-services.json`

### 4. Configure OAuth Client ID

1. In Firebase Console, go to Authentication > Sign-in method
2. Enable "Google" sign-in provider
3. Add your app's OAuth 2.0 Client IDs:
   - For Android: Use the Web client ID (not Android client ID)
   - Copy the Web client ID

### 5. Update Android Manifest (if needed)

The `google-services.json` should already be configured. If you need to verify:

Check `android/app/build.gradle` should have:
```gradle
apply plugin: 'com.google.gms.google-services'
```

And in `android/build.gradle`:
```gradle
classpath 'com.google.gms:google-services:4.3.15'
```

## iOS Setup

### 1. Configure OAuth Client ID

1. In Firebase Console, go to Authentication > Sign-in method
2. Enable "Google" sign-in provider
3. Add your iOS Bundle ID
4. Download the updated `GoogleService-Info.plist`
5. Replace the file at `ios/Runner/GoogleService-Info.plist`

### 2. Configure URL Scheme

1. Open `ios/Runner/Info.plist`
2. Add the following configuration (if not already present):

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>YOUR_REVERSED_CLIENT_ID</string>
    </array>
  </dict>
</array>
```

Replace `YOUR_REVERSED_CLIENT_ID` with the `REVERSED_CLIENT_ID` value from `GoogleService-Info.plist`.

### 3. Install Pods

```bash
cd ios
pod install
cd ..
```

## Testing

1. Run the app on a device or emulator
2. Tap "Sign in with Google"
3. You should see the Google sign-in flow
4. After successful sign-in, you should be redirected to the app

## Troubleshooting

### Android: "Sign in failed" error
- Verify SHA-1 and SHA-256 are added to Firebase
- Check that `google-services.json` is up to date
- Ensure you're using the Web client ID (not Android client ID)

### iOS: Sign-in popup doesn't appear
- Check that URL scheme is configured in `Info.plist`
- Verify `GoogleService-Info.plist` is correct
- Make sure pods are installed

### Both platforms: "Developer Error"
- Verify Google Sign-In is enabled in Firebase Console
- Check that the OAuth consent screen is configured in Google Cloud Console
- Ensure the app is added to authorized domains in Firebase

## Additional Resources

- [Firebase Authentication Documentation](https://firebase.google.com/docs/auth)
- [Google Sign-In for Flutter](https://pub.dev/packages/google_sign_in)
- [Firebase Auth Flutter Plugin](https://pub.dev/packages/firebase_auth)
