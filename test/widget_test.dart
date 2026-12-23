import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/main.dart';
import 'package:travelbuddy/models/traveller_registration_data.dart';
import 'package:travelbuddy/screens/screen1_login.dart';
import 'package:travelbuddy/screens/screen5_dashboard.dart';
import 'package:travelbuddy/screens/traveller_screen2_profile.dart';
import 'package:travelbuddy/services/auth_service.dart';

class FakeAuthService extends AuthController {
  FakeAuthService({bool initialized = true, this.newGoogleUser = false})
      : _initialized = initialized;

  final bool newGoogleUser;
  bool _pendingSetup = false;
  int cancelCount = 0;

  @override
  bool get needsProfileSetup => _user != null && _pendingSetup;

  @override
  Future<void> completeProfileSetup() async => _pendingSetup = false;

  @override
  Future<void> cancelProfileSetup() async {
    cancelCount++;
    await signOut();
    _pendingSetup = false;
  }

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
      isNewUser: newGoogleUser,
    );
    _pendingSetup = newGoogleUser && role == UserRole.traveller;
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

  Future<void> signInAsNewTraveller(WidgetTester tester) async {
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.byType(TravellerProfileScreen), findsOneWidget);
  }

  void expectBackAtLogin(FakeAuthService auth) {
    expect(auth.cancelCount, 1);
    expect(auth.currentUser, isNull);
    expect(find.byType(TravellerProfileScreen), findsNothing);
    expect(find.byType(Screen1Login), findsOneWidget);
    expect(find.text('priya.sharma@example.com'), findsNothing);
  }

  testWidgets('back button in new Google profile setup returns to login',
      (WidgetTester tester) async {
    final auth = FakeAuthService(newGoogleUser: true);
    await tester.pumpWidget(TravelBuddyApp(authService: auth));
    await tester.pumpAndSettle();
    await signInAsNewTraveller(tester);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expectBackAtLogin(auth);
  });

  testWidgets('system back in new Google profile setup returns to login',
      (WidgetTester tester) async {
    final auth = FakeAuthService(newGoogleUser: true);
    await tester.pumpWidget(TravelBuddyApp(authService: auth));
    await tester.pumpAndSettle();
    await signInAsNewTraveller(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expectBackAtLogin(auth);
  });

  testWidgets('restart during setup resumes it and back returns to login',
      (WidgetTester tester) async {
    final auth = FakeAuthService(newGoogleUser: true);
    await auth.signInWithGoogle(role: UserRole.traveller);
    await tester.pumpWidget(TravelBuddyApp(authService: auth));
    await tester.pumpAndSettle();
    expect(find.byType(TravellerProfileScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expectBackAtLogin(auth);
  });

  testWidgets('back from email registration just pops to login',
      (WidgetTester tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(TravelBuddyApp(authService: auth));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Screen1Login));
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            TravellerProfileScreen(data: TravellerRegistrationData()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(auth.cancelCount, 0);
    expect(find.byType(Screen1Login), findsOneWidget);
  });

  test('UserRole storage values round-trip', () {
    expect(UserRole.fromStorage('traveller'), UserRole.traveller);
    expect(UserRole.fromStorage('buddy'), UserRole.buddy);
    expect(UserRole.fromStorage('unknown'), isNull);
  });
}
