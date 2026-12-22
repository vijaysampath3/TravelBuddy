import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/main.dart';
import 'package:travelbuddy/screens/screen5_dashboard.dart';
import 'package:travelbuddy/services/auth_service.dart';

class FakeAuthService extends AuthController {
  FakeAuthService({bool initialized = true}) : _initialized = initialized;

  bool _initialized;
  AuthUser? _user;
  UserRole? _role;
  UserRole? lastGoogleRole;
  String? lastResetEmail;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get isConfigured => true;

  @override
  bool get isBusy => false;

  @override
  AuthUser? get currentUser => _user;

  @override
  UserRole? get role => _role;

  @override
  String? get configurationError => null;

  @override
  Future<void> initialize() async {
    _initialized = true;
    notifyListeners();
  }

  @override
  Future<AuthUser> signInWithGoogle({
    required UserRole role,
    bool rememberMe = true,
  }) async {
    lastGoogleRole = role;
    final user = AuthUser(
      uid: 'google-user-1',
      email: 'priya.sharma@example.com',
      displayName: 'Priya Sharma',
    );
    _user = user;
    _role = role;
    notifyListeners();
    return user;
  }

  @override
  Future<AuthUser> signInWithEmailPassword({
    required String email,
    required String password,
    required UserRole role,
    bool rememberMe = true,
  }) async {
    final user = AuthUser(
      uid: 'email-user-1',
      email: email,
      displayName: 'Email User',
    );
    _user = user;
    _role = role;
    notifyListeners();
    return user;
  }

  @override
  Future<AuthUser> registerWithEmailPassword({
    required String email,
    required String password,
    required UserRole role,
    String? displayName,
    bool rememberMe = true,
  }) async {
    final user = AuthUser(
      uid: 'new-user-1',
      email: email,
      displayName: displayName,
    );
    _user = user;
    _role = role;
    notifyListeners();
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    lastResetEmail = email;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _role = null;
    notifyListeners();
  }
}

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(1080, 2400);
    binding.platformDispatcher.views.first.devicePixelRatio = 1.0;
  });

  tearDown(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.resetPhysicalSize();
    binding.platformDispatcher.views.first.resetDevicePixelRatio();
  });

  testWidgets('signed-out users see onboarding and can reach login',
      (WidgetTester tester) async {
    final auth = FakeAuthService(initialized: false);
    await tester.pumpWidget(TravelBuddyApp(authService: auth));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Login as Traveller'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);

    await tester.tap(find.text('Buddy Portal'));
    await tester.pumpAndSettle();
    expect(find.text('Login as Buddy'), findsOneWidget);
  });

  testWidgets('Google sign-in uses the selected Buddy role and enters dashboard',
      (WidgetTester tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(TravelBuddyApp(authService: auth));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buddy Portal'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(auth.lastGoogleRole, UserRole.buddy);
    expect(auth.role, UserRole.buddy);
    expect(find.byType(Screen5BuddyDashboard), findsOneWidget);
  });

  test('UserRole storage values round-trip', () {
    expect(UserRole.fromStorage('traveller'), UserRole.traveller);
    expect(UserRole.fromStorage('buddy'), UserRole.buddy);
    expect(UserRole.fromStorage('unknown'), isNull);
  });
}
