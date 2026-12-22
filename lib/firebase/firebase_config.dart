import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Reads Firebase configuration at compile time from `firebase/.env`.
///
/// Run or build with:
///   flutter run --dart-define-from-file=firebase/.env
///
/// No Firebase keys are hardcoded in this file.
class FirebaseEnvConfig {
  FirebaseEnvConfig._();

  static const String projectNumber = String.fromEnvironment(
    'FIREBASE_PROJECT_NUMBER',
  );
  static const String projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );

  // Android app
  static const String androidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const String androidPackageName = String.fromEnvironment(
    'FIREBASE_ANDROID_PACKAGE_NAME',
  );
  static const String androidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );

  /// Web OAuth client ID (also used as the server client ID on Android).
  static const String oauthClientId = String.fromEnvironment(
    'FIREBASE_OAUTH_CLIENT_ID',
  );

  // Optional iOS app values. Add these to firebase/.env when building for iOS.
  static const String iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const String iosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
  );
  static const String iosApiKey = String.fromEnvironment(
    'FIREBASE_IOS_API_KEY',
  );
  static const String iosClientId = String.fromEnvironment(
    'FIREBASE_IOS_CLIENT_ID',
  );

  // Optional web app values. Add these to firebase/.env when building for web.
  static const String webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
  static const String webApiKey = String.fromEnvironment(
    'FIREBASE_WEB_API_KEY',
  );
  static const String webAuthDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
  );

  static bool get _hasBaseConfig =>
      projectNumber.isNotEmpty && projectId.isNotEmpty;

  static bool get hasAndroidConfig =>
      _hasBaseConfig && androidAppId.isNotEmpty && androidApiKey.isNotEmpty;

  static bool get hasIosConfig => _hasBaseConfig && iosAppId.isNotEmpty;

  static bool get hasWebConfig => _hasBaseConfig && webAppId.isNotEmpty;

  static String get authDomain => webAuthDomain.isNotEmpty
      ? webAuthDomain
      : (projectId.isEmpty ? '' : '$projectId.firebaseapp.com');

  /// Whether this build has enough configuration for the current platform.
  static bool get isConfigured => options != null;

  /// Platform-specific [FirebaseOptions], or null when configuration is missing.
  static FirebaseOptions? get options {
    if (!_hasBaseConfig) return null;

    if (kIsWeb) {
      if (!hasWebConfig) return null;
      final apiKey = webApiKey.isNotEmpty ? webApiKey : androidApiKey;
      if (apiKey.isEmpty) return null;
      return FirebaseOptions(
        apiKey: apiKey,
        appId: webAppId,
        messagingSenderId: projectNumber,
        projectId: projectId,
        authDomain: authDomain,
        storageBucket: storageBucket,
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        if (!hasAndroidConfig) return null;
        return FirebaseOptions(
          apiKey: androidApiKey,
          appId: androidAppId,
          messagingSenderId: projectNumber,
          projectId: projectId,
          authDomain: authDomain,
          storageBucket: storageBucket,
        );
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        if (!hasIosConfig) return null;
        final apiKey = iosApiKey.isNotEmpty ? iosApiKey : androidApiKey;
        if (apiKey.isEmpty) return null;
        return FirebaseOptions(
          apiKey: apiKey,
          appId: iosAppId,
          messagingSenderId: projectNumber,
          projectId: projectId,
          authDomain: authDomain,
          storageBucket: storageBucket,
          iosBundleId: iosBundleId.isEmpty ? null : iosBundleId,
          iosClientId: iosClientId.isEmpty ? null : iosClientId,
        );
      default:
        return null;
    }
  }

  static String get configurationError {
    if (!_hasBaseConfig) {
      return 'Firebase is not configured. Run the app with '
          '--dart-define-from-file=firebase/.env.';
    }
    if (kIsWeb) {
      return 'Firebase web configuration is missing. Add FIREBASE_WEB_APP_ID '
          '(and optionally FIREBASE_WEB_API_KEY) to firebase/.env.';
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Firebase Android configuration is missing. Check '
            'FIREBASE_ANDROID_APP_ID and FIREBASE_ANDROID_API_KEY in '
            'firebase/.env.';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return 'Firebase iOS configuration is missing. Add '
            'FIREBASE_IOS_APP_ID (and the optional iOS keys) to firebase/.env.';
      default:
        return 'Firebase authentication is not configured for this platform. '
            'Use the Android or iOS app.';
    }
  }

  /// Google server (web) client ID used by google_sign_in on Android.
  static String get googleServerClientId => oauthClientId;

  /// iOS OAuth client ID used by google_sign_in on iOS/macOS.
  static String get googleIosClientId => iosClientId;
}
