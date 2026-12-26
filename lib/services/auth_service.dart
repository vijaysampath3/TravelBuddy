import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase/firebase_config.dart';
import 'booking_service.dart';
import 'role_sync_service.dart';
import 'sos_service.dart';
import 'supabase_service.dart';

/// The two portals that a Firebase account can enter.
enum UserRole {
  traveller('traveller', 'Traveller'),
  buddy('buddy', 'Buddy');

  const UserRole(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static UserRole? fromStorage(String? value) {
    for (final role in UserRole.values) {
      if (role.storageValue == value) return role;
    }
    return null;
  }
}

/// A small, UI-friendly representation of the signed-in Firebase user.
class AuthUser {
  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    this.emailVerified = false,
    this.isNewUser = false,
  });

  factory AuthUser.fromFirebase(User user, {bool isNewUser = false}) {
    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
      isNewUser: isNewUser,
    );
  }

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool emailVerified;
  final bool isNewUser;
}

/// A user-safe authentication error. Cancellation is separated so the UI can
/// avoid showing an error when the user simply closes the Google account picker.
class AuthException implements Exception {
  const AuthException(
    this.code,
    this.message, {
    this.isCancellation = false,
  });

  final String code;
  final String message;
  final bool isCancellation;

  @override
  String toString() => message;
}

/// The interface used by the UI. Keeping this separate from [AuthService]
/// makes it possible to inject a fake controller in widget tests.
abstract class AuthController extends ChangeNotifier {
  bool get isInitialized;
  bool get isConfigured;
  bool get isBusy;
  AuthUser? get currentUser;
  UserRole? get role;
  String? get configurationError;

  bool get isSignedIn => currentUser != null && role != null;

  /// True while a new Google traveller is signed in but has not finished the
  /// profile setup flow yet.
  bool get needsProfileSetup;

  /// Marks the current user's profile setup as finished.
  Future<void> completeProfileSetup();

  /// Abandons profile setup: deletes the just-created account and signs out,
  /// so the person is a new user again the next time they sign in.
  Future<void> cancelProfileSetup();

  Future<void> initialize();

  Future<AuthUser> signInWithGoogle({
    required UserRole role,
    bool rememberMe = true,
  });

  Future<AuthUser> signInWithEmailPassword({
    required String email,
    required String password,
    required UserRole role,
    bool rememberMe = true,
  });

  Future<AuthUser> registerWithEmailPassword({
    required String email,
    required String password,
    required UserRole role,
    String? displayName,
    bool rememberMe = true,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}

class AuthService extends AuthController {
  AuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    Future<SharedPreferences> Function()? preferencesLoader,
  })  : _firebaseAuth = firebaseAuth,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
        _preferencesLoader =
            preferencesLoader ?? SharedPreferences.getInstance;

  static final AuthService instance = AuthService();

  static const String _roleKey = 'auth.role';
  static const String _roleUidKey = 'auth.roleUid';
  static const String _rememberMeKey = 'auth.rememberMe';
  static const String _pendingSetupUidKey = 'auth.pendingSetupUid';

  final FirebaseAuth? _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final Future<SharedPreferences> Function() _preferencesLoader;

  FirebaseAuth? _auth;
  SharedPreferences? _preferences;
  StreamSubscription<User?>? _authSubscription;
  Future<void>? _initialization;

  AuthUser? _currentUser;
  UserRole? _role;
  bool _initialized = false;
  bool _busy = false;
  bool _googleInitialized = false;
  bool _rememberMe = true;
  String? _configurationError;

  /// Uid of the Google account whose profile setup is unfinished. It survives
  /// restarts and sign-outs so that account is still treated as new.
  String? _pendingSetupUid;

  /// Kept in memory only, to re-authenticate if Firebase asks for a recent
  /// login before deleting an abandoned account.
  AuthCredential? _googleCredential;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get isConfigured =>
      _configurationError == null && FirebaseEnvConfig.isConfigured;

  @override
  bool get isBusy => _busy;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  UserRole? get role => _role;

  @override
  String? get configurationError => _configurationError;

  @override
  bool get needsProfileSetup =>
      _role == UserRole.traveller &&
      _currentUser != null &&
      _currentUser!.uid == _pendingSetupUid;

  @override
  Future<void> initialize() {
    if (_initialized) return Future<void>.value();
    return _initialization ??= _initialize();
  }

  Future<void> _initialize() async {
    try {
      _preferences = await _preferencesLoader();
      _rememberMe = _preferences?.getBool(_rememberMeKey) ?? true;
      _pendingSetupUid = _preferences?.getString(_pendingSetupUidKey);
    } catch (_) {
      // Auth can still work if local preferences are unavailable.
      _preferences = null;
    }

    if (!FirebaseEnvConfig.isConfigured) {
      _configurationError = FirebaseEnvConfig.configurationError;
      _initialized = true;
      notifyListeners();
      return;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: FirebaseEnvConfig.options);
      }
      _auth = _firebaseAuth ?? FirebaseAuth.instance;
      _authSubscription = _auth!.authStateChanges().listen(
        _handleAuthStateChanged,
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('Firebase auth state error: $error');
        },
      );

      final existingUser = _auth!.currentUser;
      if (existingUser != null) {
        final restoredRole = _storedRoleFor(existingUser);
        if (!_rememberMe || restoredRole == null) {
          // A remembered role is required to know which portal to restore.
          await _auth!.signOut();
          await _clearStoredRole();
        } else {
          _applyUser(existingUser, restoredRole);
          unawaited(
            RoleSyncService.report(existingUser, restoredRole.storageValue),
          );
        }
      }
    } on FirebaseException catch (error) {
      _configurationError =
          'Firebase initialization failed: ${error.message ?? error.code}';
      debugPrint(_configurationError);
    } catch (error) {
      _configurationError = 'Firebase initialization failed. Please try again.';
      debugPrint('Firebase initialization error: $error');
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  void _handleAuthStateChanged(User? user) {
    // Sign-in methods below update the state themselves once the role has been
    // saved. Ignoring intermediate stream events prevents a short flash of the
    // wrong portal (or a signed-in state without a role).
    if (_busy) return;

    if (user == null) {
      _applySignedOut();
      return;
    }

    final storedRole = _storedRoleFor(user);
    if (storedRole == null) {
      unawaited(_auth?.signOut());
      _applySignedOut();
      return;
    }
    _applyUser(user, storedRole);
  }

  void _applyUser(User user, UserRole role) {
    _currentUser = AuthUser.fromFirebase(user);
    _role = role;
    notifyListeners();
  }

  void _applySignedOut() {
    if (_currentUser == null && _role == null) return;
    _currentUser = null;
    _role = null;
    notifyListeners();
  }

  void _setBusy(bool value) {
    if (_busy == value) return;
    _busy = value;
    notifyListeners();
  }

  UserRole? _storedRoleFor(User user) {
    final storedUid = _preferences?.getString(_roleUidKey);
    if (storedUid == null || storedUid != user.uid) return null;
    return UserRole.fromStorage(_preferences?.getString(_roleKey));
  }

  Future<void> _persistRole(
    User user,
    UserRole role,
    bool rememberMe,
  ) async {
    unawaited(RoleSyncService.report(user, role.storageValue));
    _rememberMe = rememberMe;
    final preferences = _preferences;
    if (preferences == null) return;
    try {
      await preferences.setString(_roleKey, role.storageValue);
      await preferences.setString(_roleUidKey, user.uid);
      await preferences.setBool(_rememberMeKey, rememberMe);
    } catch (error) {
      debugPrint('Could not persist auth role: $error');
    }
  }

  Future<void> _clearStoredRole() async {
    final preferences = _preferences;
    if (preferences == null) return;
    try {
      await preferences.remove(_roleKey);
      await preferences.remove(_roleUidKey);
    } catch (error) {
      debugPrint('Could not clear stored auth role: $error');
    }
  }

  Future<void> _setPendingSetupUid(String? uid) async {
    _pendingSetupUid = uid;
    try {
      if (uid == null) {
        await _preferences?.remove(_pendingSetupUidKey);
      } else {
        await _preferences?.setString(_pendingSetupUidKey, uid);
      }
    } catch (error) {
      debugPrint('Could not persist profile setup state: $error');
    }
  }

  Future<void> _ensureReady() async {
    if (!_initialized) await initialize();
    if (_configurationError != null) {
      throw AuthException('configuration-error', _configurationError!);
    }
    if (_auth == null) {
      throw const AuthException(
        'configuration-error',
        'Firebase authentication is not available. Please restart the app.',
      );
    }
  }

  Future<void> _applyWebPersistence(bool rememberMe) async {
    if (!kIsWeb || _auth == null) return;
    await _auth!.setPersistence(
      rememberMe ? Persistence.LOCAL : Persistence.SESSION,
    );
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;

    if (!_googleSignIn.supportsAuthenticate()) {
      throw const AuthException(
        'unsupported-platform',
        'Google sign-in is not available on this platform. '
        'Please use the Android or iOS app.',
      );
    }

    final serverClientId = FirebaseEnvConfig.googleServerClientId;
    if (serverClientId.isEmpty) {
      throw const AuthException(
        'configuration-error',
        'Google Sign-In is missing FIREBASE_OAUTH_CLIENT_ID. '
        'Add the web OAuth client ID to firebase/.env.',
      );
    }

    final isApplePlatform = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);
    final iosClientId = FirebaseEnvConfig.googleIosClientId;

    await _googleSignIn.initialize(
      clientId: isApplePlatform && iosClientId.isNotEmpty ? iosClientId : null,
      serverClientId: serverClientId,
    );
    _googleInitialized = true;
  }

  @override
  Future<AuthUser> signInWithGoogle({
    required UserRole role,
    bool rememberMe = true,
  }) async {
    await _ensureReady();
    if (_busy) {
      throw const AuthException(
        'sign-in-in-progress',
        'A sign-in is already in progress.',
      );
    }

    _setBusy(true);
    var googleAccountSelected = false;
    try {
      await _ensureGoogleInitialized();
      final account = await _googleSignIn.authenticate();
      googleAccountSelected = true;

      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthException(
          'missing-id-token',
          'Google did not return an ID token. Please try again.',
        );
      }

      await _applyWebPersistence(rememberMe);
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _auth!.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthException(
          'missing-user',
          'Firebase did not return a user account. Please try again.',
        );
      }

      await _updateProfileFromGoogle(user, account);
      final isNewUser =
          (userCredential.additionalUserInfo?.isNewUser ?? false) ||
              user.uid == _pendingSetupUid;
      if (isNewUser && role == UserRole.traveller) {
        _googleCredential = credential;
        await _setPendingSetupUid(user.uid);
      } else if (user.uid == _pendingSetupUid) {
        // The account is now in use through the Buddy portal.
        await _setPendingSetupUid(null);
      }
      await _persistRole(user, role, rememberMe);
      _applyUser(user, role);
      return AuthUser.fromFirebase(user, isNewUser: isNewUser);
    } on AuthException {
      rethrow;
    } on GoogleSignInException catch (error) {
      throw _mapGoogleSignInException(error);
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    } catch (error) {
      debugPrint('Google sign-in error: $error');
      throw const AuthException(
        'google-sign-in-failed',
        'Google sign-in failed. Please try again.',
      );
    } finally {
      if (googleAccountSelected && _currentUser == null) {
        // Do not leave a Google account selected when Firebase sign-in failed.
        try {
          await _googleSignIn.signOut();
        } catch (_) {}
      }
      _setBusy(false);
    }
  }

  Future<void> _updateProfileFromGoogle(
    User user,
    GoogleSignInAccount account,
  ) async {
    try {
      final displayName = account.displayName?.trim();
      if (displayName != null &&
          displayName.isNotEmpty &&
          user.displayName != displayName) {
        await user.updateDisplayName(displayName);
      }
      final photoUrl = account.photoUrl;
      if (photoUrl != null &&
          photoUrl.isNotEmpty &&
          user.photoURL != photoUrl) {
        await user.updatePhotoURL(photoUrl);
      }
    } catch (error) {
      // Profile enrichment is best-effort; authentication already succeeded.
      debugPrint('Could not update Firebase profile: $error');
    }
  }

  @override
  Future<AuthUser> signInWithEmailPassword({
    required String email,
    required String password,
    required UserRole role,
    bool rememberMe = true,
  }) async {
    await _ensureReady();
    if (_busy) {
      throw const AuthException(
        'sign-in-in-progress',
        'A sign-in is already in progress.',
      );
    }

    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty) {
      throw const AuthException('invalid-email', 'Enter your email address.');
    }
    if (password.isEmpty) {
      throw const AuthException('invalid-password', 'Enter your password.');
    }

    _setBusy(true);
    try {
      await _applyWebPersistence(rememberMe);
      final credential = await _auth!.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          'missing-user',
          'Firebase did not return a user account. Please try again.',
        );
      }
      if (user.uid == _pendingSetupUid) await _setPendingSetupUid(null);
      await _persistRole(user, role, rememberMe);
      _applyUser(user, role);
      return AuthUser.fromFirebase(user);
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    } catch (error) {
      debugPrint('Email sign-in error: $error');
      throw const AuthException(
        'sign-in-failed',
        'Could not sign in. Please try again.',
      );
    } finally {
      _setBusy(false);
    }
  }

  @override
  Future<AuthUser> registerWithEmailPassword({
    required String email,
    required String password,
    required UserRole role,
    String? displayName,
    bool rememberMe = true,
  }) async {
    await _ensureReady();
    if (_busy) {
      throw const AuthException(
        'sign-in-in-progress',
        'A sign-in is already in progress.',
      );
    }

    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty) {
      throw const AuthException('invalid-email', 'Enter your email address.');
    }
    if (password.length < 6) {
      throw const AuthException(
        'weak-password',
        'Password must be at least 6 characters long.',
      );
    }

    _setBusy(true);
    try {
      await _applyWebPersistence(rememberMe);
      final credential = await _auth!.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          'missing-user',
          'Firebase did not return a user account. Please try again.',
        );
      }

      final name = displayName?.trim();
      if (name != null && name.isNotEmpty) {
        try {
          await user.updateDisplayName(name);
        } catch (error) {
          debugPrint('Could not save display name: $error');
        }
      }
      try {
        await user.sendEmailVerification();
      } catch (error) {
        debugPrint('Could not send verification email: $error');
      }

      await _persistRole(user, role, rememberMe);
      _applyUser(user, role);
      return AuthUser.fromFirebase(user);
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    } catch (error) {
      debugPrint('Registration error: $error');
      throw const AuthException(
        'registration-failed',
        'Could not create your account. Please try again.',
      );
    } finally {
      _setBusy(false);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _ensureReady();
    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty) {
      throw const AuthException('invalid-email', 'Enter your email address.');
    }

    try {
      await _auth!.sendPasswordResetEmail(email: normalizedEmail);
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    } catch (error) {
      debugPrint('Password reset error: $error');
      throw const AuthException(
        'password-reset-failed',
        'Could not send the password reset email. Please try again.',
      );
    }
  }

  @override
  Future<void> completeProfileSetup() async {
    if (!needsProfileSetup) return;
    _googleCredential = null;
    await _setPendingSetupUid(null);
  }

  @override
  Future<void> cancelProfileSetup() async {
    if (_busy) return;
    final user = _auth?.currentUser;
    // Only ever delete an account that never finished setup.
    final shouldDelete =
        needsProfileSetup && user != null && user.uid == _pendingSetupUid;

    _setBusy(true);
    var deleted = false;
    if (shouldDelete) {
      try {
        await _deleteAccount(user).timeout(const Duration(seconds: 10));
        deleted = true;
      } catch (error) {
        // Still sign out. The pending marker is kept, so signing in again on
        // this device goes back to profile setup.
        debugPrint('Could not delete the unfinished account: $error');
      }
    }
    _googleCredential = null;
    await signOut();
    if (deleted) await _setPendingSetupUid(null);
  }

  Future<void> _deleteAccount(User user) async {
    try {
      await user.delete();
    } on FirebaseAuthException catch (error) {
      final credential = _googleCredential;
      if (error.code != 'requires-recent-login' || credential == null) rethrow;
      await user.reauthenticateWithCredential(credential);
      await user.delete();
    }
  }

  @override
  Future<void> signOut() async {
    SosService.instance.stop();
    BookingService.instance.clear();
    if (!_initialized) await initialize();
    _setBusy(true);
    try {
      await _auth?.signOut();
    } catch (error) {
      debugPrint('Firebase sign-out error: $error');
    }
    try {
      if (_googleInitialized) await _googleSignIn.signOut();
    } catch (error) {
      debugPrint('Google sign-out error: $error');
    }
    await _clearStoredRole();
    await SupabaseService.instance.signOut();
    _currentUser = null;
    _role = null;
    _setBusy(false);
    notifyListeners();
  }

  AuthException _mapGoogleSignInException(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
        return const AuthException(
          'google-cancelled',
          'Google sign-in was cancelled.',
          isCancellation: true,
        );
      case GoogleSignInExceptionCode.interrupted:
        return const AuthException(
          'google-interrupted',
          'Google sign-in was interrupted. Please try again.',
        );
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        return const AuthException(
          'google-configuration-error',
          'Google Sign-In is not configured correctly for this app. '
          'Check the Android package, SHA-1 fingerprint and OAuth client ID '
          'in Firebase.',
        );
      case GoogleSignInExceptionCode.uiUnavailable:
        return const AuthException(
          'google-ui-unavailable',
          'Google Sign-In could not be shown. Please try again.',
        );
      case GoogleSignInExceptionCode.userMismatch:
        return const AuthException(
          'google-user-mismatch',
          'A different Google account is already signed in. '
          'Please restart the app and try again.',
        );
      case GoogleSignInExceptionCode.unknownError:
        return AuthException(
          'google-unknown-error',
          error.description?.isNotEmpty == true
              ? 'Google sign-in failed: ${error.description}'
              : 'Google sign-in failed. Please try again.',
        );
    }
  }

  AuthException _mapFirebaseAuthException(FirebaseAuthException error) {
    switch (error.code) {
      case 'account-exists-with-different-credential':
        return const AuthException(
          'account-exists',
          'An account already exists for this email with another sign-in '
          'method. Use that method to continue.',
        );
      case 'email-already-in-use':
        return const AuthException(
          'email-already-in-use',
          'An account already exists for this email. Please sign in instead.',
        );
      case 'invalid-email':
        return const AuthException(
          'invalid-email',
          'Enter a valid email address.',
        );
      case 'weak-password':
        return const AuthException(
          'weak-password',
          'Password must be at least 6 characters long.',
        );
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthException(
          'invalid-credentials',
          'Incorrect email or password. If you signed up with Google, '
          'use Continue with Google.',
        );
      case 'user-disabled':
        return const AuthException(
          'user-disabled',
          'This account has been disabled. Please contact support.',
        );
      case 'too-many-requests':
        return const AuthException(
          'too-many-requests',
          'Too many attempts. Please wait a moment and try again.',
        );
      case 'network-request-failed':
        return const AuthException(
          'network-error',
          'Network error. Check your internet connection and try again.',
        );
      case 'operation-not-allowed':
        return const AuthException(
          'operation-not-allowed',
          'This sign-in method is not enabled in Firebase Console.',
        );
      case 'requires-recent-login':
        return const AuthException(
          'requires-recent-login',
          'Please sign in again before making this change.',
        );
      case 'credential-already-in-use':
        return const AuthException(
          'credential-already-in-use',
          'This Google account is already linked to another user.',
        );
      default:
        debugPrint(
          'Unhandled FirebaseAuthException: ${error.code} ${error.message}',
        );
        return AuthException(
          'firebase-auth-error',
          error.message?.isNotEmpty == true
              ? 'Authentication failed: ${error.message}'
              : 'Authentication failed. Please try again.',
        );
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
