# Firebase Authentication

Firebase Authentication is wired into the app for both portals:

- **Traveller** (`TravellerHomeScreen`)
- **Buddy** (`Screen5BuddyDashboard`)

Supported sign-in methods:

- **Continue with Google** (Google account picker -> Google ID token -> Firebase credential)
- **Email and password** (login, registration, and password reset email)

## Files

- `firebase/.env` — actual Firebase values (**gitignored**)
- `firebase/.env.example` — safe template with placeholder values
- `lib/firebase/firebase_config.dart` — reads values from `.env` via `String.fromEnvironment`
- `lib/services/auth_service.dart` — Firebase Auth + Google Sign-In logic, role persistence, error mapping
- `lib/services/auth_scope.dart` — exposes the auth controller to the widget tree
- `lib/screens/auth_gate.dart` — restores a remembered session and opens the correct portal

## Run

```bash
flutter pub get
flutter run -d <device-id> --dart-define-from-file=firebase/.env
```

Builds must also pass `--dart-define-from-file=firebase/.env` (for example
`flutter build apk --release --dart-define-from-file=firebase/.env`). Without
it the app still opens, but authentication is disabled and shows a clear
configuration message.

## Firebase Console checklist

1. **Authentication > Sign-in method**: enable **Google** and **Email/Password**.
2. **Project settings > Your apps > Android app `travel.buddy`**:
   - The Android `applicationId` in `android/app/build.gradle.kts` is `travel.buddy`
     so it matches the Firebase Android app.
   - Add the SHA-1 and SHA-256 fingerprints for every signing key you use
     (debug and release). On Windows, get the debug fingerprint with:

     ```powershell
     keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
     ```

     Also add fingerprints for your upload/release keystore before shipping.
3. **`FIREBASE_OAUTH_CLIENT_ID`** in `firebase/.env` must be the **Web client
   ID** (`client_type: 3`) from the same Firebase project. On Android it is
   passed to `google_sign_in` as `serverClientId`; the Google account picker
   will fail with a configuration error if the package name, SHA fingerprint,
   or this client ID is wrong.
4. The current setup initializes Firebase from Dart (`FirebaseOptions`), so
   `google-services.json` is **not required** by the build. If you later add
   the Google Services Gradle plugin, place the file at
   `android/app/google-services.json` (already gitignored) and make sure its
   package name is `travel.buddy`.

## How it behaves

- Tapping **Continue with Google** in Traveller mode or Buddy mode opens the
  real Google account picker, signs into Firebase, stores the selected role,
  and routes to that portal. New Google users are created automatically.
- **New Traveller?** and **New to Travel Buddy?** create a Firebase
  email/password account at the end of registration and sign the user in.
- **Forgot Password?** sends a real Firebase password reset email.
- **Remember Me** controls whether the session is restored after a full app
  restart. On web it maps to Firebase `LOCAL` vs `SESSION` persistence.
- Signing out from either profile clears Firebase, Google, and the stored role.
- Auth roles are stored locally in `SharedPreferences` for routing. For a
  production backend, enforce roles with Firestore rules or Firebase custom
  claims instead of trusting local storage.

## Other platforms

- **iOS/macOS**: add `FIREBASE_IOS_APP_ID`, `FIREBASE_IOS_BUNDLE_ID`,
  `FIREBASE_IOS_API_KEY`, and `FIREBASE_IOS_CLIENT_ID` to `firebase/.env`,
  register the iOS app in Firebase, and add the `GCP_CLIENT_ID` URL scheme to
  `ios/Runner/Info.plist` as described by `google_sign_in_ios`.
- **Web**: the current custom "Continue with Google" button calls the native
  `authenticate()` API, so Google sign-in is not supported on Flutter web yet.
  Use the Android/iOS app, or add the web SDK-rendered Google button
  (`google_sign_in_web`) and web app settings to `firebase/.env`.
