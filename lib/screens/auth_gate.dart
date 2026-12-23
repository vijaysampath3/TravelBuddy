import 'package:flutter/material.dart';

import '../models/traveller_registration_data.dart';
import '../services/auth_scope.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'screen0_onboarding.dart';
import 'screen5_dashboard.dart';
import 'traveller_screen2_profile.dart';
import 'traveller_screen7_home.dart';

/// Decides which root screen to show from the persisted Firebase session.
///
/// Signed-in users go straight to their portal's home; signed-out users see
/// the onboarding flow first.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);

    if (!auth.isInitialized) {
      return const _AuthLoadingScreen();
    }

    final user = auth.currentUser;
    final role = auth.role;
    if (user != null && role != null) {
      switch (role) {
        case UserRole.traveller:
          if (auth.needsProfileSetup) {
            // The app was restarted before profile setup was finished.
            return TravellerProfileScreen(
              key: ValueKey('traveller-setup-${user.uid}'),
              data: TravellerRegistrationData(
                fullName: user.displayName?.trim() ?? '',
                email: user.email?.trim() ?? '',
                profileImagePath: user.photoUrl?.trim() ?? '',
              ),
            );
          }
          return TravellerHomeScreen(
            key: ValueKey('traveller-home-${user.uid}'),
            data: TravellerRegistrationData(
              fullName: user.displayName?.trim() ?? '',
              email: user.email?.trim() ?? '',
              phoneNumber: '',
              countryCode: '+91',
              profileImagePath: user.photoUrl?.isNotEmpty == true
                  ? user.photoUrl!
                  : '',
            ),
          );
        case UserRole.buddy:
          return Screen5BuddyDashboard(
            key: ValueKey('buddy-home-${user.uid}'),
          );
      }
    }

    return const OnboardingScreen();
  }
}

class _AuthLoadingScreen extends StatelessWidget {
  const _AuthLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Travel ',
                      style: AppTheme.serif(
                        fontSize: 28,
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                    TextSpan(
                      text: 'Buddy',
                      style: AppTheme.serif(
                        fontSize: 28,
                        color: AppTheme.darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppTheme.primaryOrange,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
