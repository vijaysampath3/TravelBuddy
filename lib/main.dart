import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/buddy_registration_data.dart';
import 'screens/auth_gate.dart';
import 'services/auth_scope.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'theme/app_typography.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  final authService = AuthService.instance;
  await authService.initialize();

  runApp(TravelBuddyApp(authService: authService));
}

class TravelBuddyApp extends StatefulWidget {
  final AuthController? authService;

  const TravelBuddyApp({super.key, this.authService});

  @override
  State<TravelBuddyApp> createState() => _TravelBuddyAppState();
}

class _TravelBuddyAppState extends State<TravelBuddyApp> {
  final BuddyRegistrationData _registrationData = BuddyRegistrationData();
  late final AuthController _auth;
  String? _lastSyncedUid;

  @override
  void initState() {
    super.initState();
    _auth = widget.authService ?? AuthService.instance;
    _auth.addListener(_syncBuddyRegistrationData);
    if (!_auth.isInitialized) {
      unawaited(_auth.initialize());
    }
    _syncBuddyRegistrationData();
  }

  @override
  void dispose() {
    _auth.removeListener(_syncBuddyRegistrationData);
    super.dispose();
  }

  /// Copies the signed-in Google/Firebase identity into the buddy registration
  /// model so the Buddy dashboard shows the real account name and email.
  void _syncBuddyRegistrationData() {
    final user = _auth.currentUser;
    if (user == null) {
      if (_lastSyncedUid != null) {
        // Do not leak one account's identity into the next sign-in.
        _registrationData
          ..fullName = ''
          ..emailAddress = ''
          ..loginEmail = ''
          ..password = '';
      }
      _lastSyncedUid = null;
      return;
    }
    if (_auth.role != UserRole.buddy || _lastSyncedUid == user.uid) return;
    _lastSyncedUid = user.uid;

    final displayName = user.displayName?.trim();
    final email = user.email?.trim();
    _registrationData.fullName =
        displayName != null && displayName.isNotEmpty ? displayName : '';
    if (email != null && email.isNotEmpty) {
      _registrationData.emailAddress = email;
      _registrationData.loginEmail = email;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      auth: _auth,
      child: RegistrationScope(
        data: _registrationData,
        child: MaterialApp(
          title: 'Travel Buddy',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppTheme.creamBg,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppTheme.primaryOrange,
              primary: AppTheme.primaryOrange,
              surface: AppTheme.creamBg,
            ),
            fontFamily: AppTypography.contentFont,
            textTheme: AppTypography.textTheme,
          ),
          home: const AuthGate(),
        ),
      ),
    );
  }
}
