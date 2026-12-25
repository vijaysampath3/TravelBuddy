import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/traveller_registration_data.dart';
import '../services/sos_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

class TravellerSosScreen extends StatefulWidget {
  final TravellerRegistrationData data;
  final VoidCallback? onBackToHome;

  /// Defaults to the app-wide [SosService.instance].
  final SosService? service;

  const TravellerSosScreen({
    super.key,
    required this.data,
    this.onBackToHome,
    this.service,
  });

  @override
  State<TravellerSosScreen> createState() => _TravellerSosScreenState();
}

class _TravellerSosScreenState extends State<TravellerSosScreen>
    with SingleTickerProviderStateMixin {
  static const MethodChannel _sosChannel = MethodChannel('travelbuddy/sos_sound');

  late final SosService _sos = widget.service ?? SosService.instance;
  // Kept so a change can be noticed, for example when the team closes the alert.
  late bool _wasActive = _sos.isActive;
  bool get _isAlertActive => _sos.isActive;
  bool get _isDelivered => _sos.isActive && _sos.code != null;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  Timer? _soundRepeatTimer;

  @override
  void initState() {
    super.initState();
    _sos.addListener(_onSosChanged);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.96, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _sos.removeListener(_onSosChanged);
    _soundRepeatTimer?.cancel();
    _stopEmergencySound();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _playEmergencySound() async {
    HapticFeedback.heavyImpact();
    try {
      await _sosChannel.invokeMethod('playAlert');
    } catch (_) {
      // Fallback for hot reload or non-Android platforms
      await SystemSound.play(SystemSoundType.alert);
    }
  }

  Future<void> _stopEmergencySound() async {
    try {
      await _sosChannel.invokeMethod('stopAlert');
    } catch (_) {
      // Ignore when channel is unavailable
    }
  }

  void _onSosChanged() {
    if (_wasActive && !_sos.isActive) {
      _soundRepeatTimer?.cancel();
      _stopEmergencySound();
    }
    _wasActive = _sos.isActive;
    setState(() {});
  }

  void _onSosPressed() {
    if (_sos.isCancelling) return;
    if (_isAlertActive) {
      _cancelAlert();
    } else {
      _triggerAlert();
    }
  }

  void _triggerAlert() {
    final data = widget.data;
    final phone = data.phoneNumber.trim();
    _sos.start(SosContact(
      name: data.fullName,
      phone: phone.isEmpty || phone.startsWith('+')
          ? phone
          : '${data.countryCode} $phone',
      emergencyName: data.emergencyContactName,
      emergencyPhone: data.emergencyContactPhone,
    ));
    _playEmergencySound();

    // Repeat alert chime briefly while active (3 pulses) so it's unmistakable
    _soundRepeatTimer?.cancel();
    int pulses = 0;
    _soundRepeatTimer = Timer.periodic(const Duration(milliseconds: 1500), (t) {
      pulses++;
      if (!mounted || !_isAlertActive || pulses >= 3) {
        t.cancel();
        return;
      }
      _playEmergencySound();
    });

    _showAlertDialog();
  }

  Future<void> _cancelAlert() async {
    _soundRepeatTimer?.cancel();
    _stopEmergencySound();
    HapticFeedback.mediumImpact();
    final result = await _sos.cancel();
    if (!mounted) return;
    _showMessage(switch (result) {
      SosCancelResult.cancelled => 'Emergency SOS Alert Cancelled',
      SosCancelResult.stoppedUnconfirmed =>
        'SOS stopped. We could not reach our team to confirm it.',
      SosCancelResult.failed =>
        'Not cancelled: we could not reach our team. Check your connection and try again.',
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTypography.notification(color: Colors.white),
        ),
        backgroundColor: AppTheme.darkNavy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.only(bottom: 100, left: 32, right: 32),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _open(Uri uri, String failure) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('$uri could not be opened: $error');
    }
    if (!opened && mounted) _showMessage(failure);
  }

  Future<void> _callEmergencyNumber() => _open(
        Uri(scheme: 'tel', path: '112'),
        'Your phone could not start the call. Please dial 112 yourself.',
      );

  /// Opens the map, or the settings that stop the phone from being located.
  Future<void> _onLocationAction() async {
    final position = _sos.position;
    if (_sos.locationIssue == SosLocationIssue.turnedOff) {
      await Geolocator.openLocationSettings();
    } else if (_sos.locationIssue == SosLocationIssue.denied) {
      await Geolocator.openAppSettings();
    } else if (position != null) {
      await _open(
        Uri.https('www.google.com', '/maps/search/', {
          'api': '1',
          'query': '${position.latitude},${position.longitude}',
        }),
        'The map could not be opened.',
      );
    }
  }

  // What the screen says. Only ever what has really happened.

  String get _dialogTitle => switch (_sos.phase) {
        SosPhase.sending =>
          _sos.lastSendFailed ? 'Not Sent Yet' : 'Sending Your SOS',
        SosPhase.sent => 'SOS Sent',
        SosPhase.acknowledged => 'Our Team Has Seen It',
        SosPhase.resolved => 'SOS Closed',
        SosPhase.idle => 'SOS Not Active',
      };

  String get _dialogMessage => switch (_sos.phase) {
        SosPhase.sending => _sos.lastSendFailed
            ? 'We could not reach the Travel Buddy team. We keep trying while the app is open. If you are in danger, call 112 now.'
            : 'Contacting the Travel Buddy team. If you are in danger, call 112 now.',
        SosPhase.sent =>
          'The Travel Buddy team has your alert ${_sos.code}. Keep the app open so they can follow your location. If you are in danger, call 112 now.',
        SosPhase.acknowledged =>
          'Someone on the Travel Buddy team is looking at your alert ${_sos.code}. Keep the app open. If you are in danger, call 112 now.',
        SosPhase.resolved =>
          'The Travel Buddy team closed your alert ${_sos.code}. Send a new SOS if you still need help.',
        SosPhase.idle => 'No alert is being sent.',
      };

  String get _locationSummary {
    if (!_sos.isActive) return 'Location is not being shared';
    final issue = _sos.locationIssue;
    if (_sos.position == null || issue == SosLocationIssue.denied) {
      return switch (issue) {
        SosLocationIssue.turnedOff => 'Location is turned off',
        SosLocationIssue.denied => 'Location is not allowed',
        SosLocationIssue.unavailable => 'Still looking for your location',
        null => 'Finding your location',
      };
    }
    return _sos.positionDelivered
        ? 'Location shared with our team'
        : 'Location found, sending it';
  }

  String get _coordinates {
    final position = _sos.position;
    if (position == null) return 'Live Location';
    final lat = position.latitude, lng = position.longitude;
    return '${lat.abs().toStringAsFixed(4)}° ${lat < 0 ? 'S' : 'N'}, '
        '${lng.abs().toStringAsFixed(4)}° ${lng < 0 ? 'W' : 'E'}';
  }

  String get _locationDetail {
    final position = _sos.position;
    if (!_sos.isActive) return 'Shared only when you send an SOS';
    if (position == null || _sos.locationIssue == SosLocationIssue.denied) {
      return _locationSummary;
    }
    return '${TimeOfDay.fromDateTime(position.at.toLocal()).format(context)}'
        ' • Accuracy: ±${position.accuracy.round()} m';
  }

  String? get _locationActionLabel => switch (_sos.locationIssue) {
        SosLocationIssue.turnedOff || SosLocationIssue.denied => 'Turn On',
        _ => _sos.position == null ? null : 'Open Map',
      };

  void _showAlertDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => ListenableBuilder(
        listenable: _sos,
        builder: (ctx, _) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF7),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFFEE2E2), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFDC2626).withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated Siren / Shield Badge
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF5E36), Color(0xFFDC2626)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _dialogTitle,
                textAlign: TextAlign.center,
                style: AppTypography.headingMedium(color: const Color(0xFFB91C1C)),
              ),
              const SizedBox(height: 8),
              Text(
                _dialogMessage,
                textAlign: TextAlign.center,
                style: AppTypography.body(height: 1.45, color: AppTheme.darkNavy),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: _sos.positionDelivered
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFFF5EB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _sos.positionDelivered
                        ? const Color(0xFFBBF7D0)
                        : AppTheme.softBorder,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _sos.positionDelivered
                          ? Icons.verified_rounded
                          : Icons.location_searching_rounded,
                      color: _sos.positionDelivered
                          ? const Color(0xFF15803D)
                          : AppTheme.slateText,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _locationSummary,
                        style: AppTypography.label(
                          color: _sos.positionDelivered
                              ? const Color(0xFF15803D)
                              : AppTheme.slateText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Color(0xFFDC2626)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _callEmergencyNumber();
                      },
                      icon: const Icon(Icons.call_rounded, color: Color(0xFFDC2626), size: 18),
                      label: Text(
                        'Call 112',
                        style: AppTypography.button(color: const Color(0xFFDC2626)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(
                        'Got It',
                        style: AppTypography.button(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.data.fullName.isNotEmpty
        ? widget.data.fullName
        : 'Traveller';
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return ColoredBox(
      color: const Color(0xFFFAEEE2),
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 10, 16, bottomInset + 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. TOP HEADER BAR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: widget.onBackToHome ?? () => Navigator.maybePop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBF7),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.softBorder),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFDC9566).withValues(alpha: 0.14),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppTheme.darkNavy,
                        size: 20,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      '24/7 Emergency SOS',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionTitle(color: const Color(0xFFB91C1C)),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _isAlertActive
                          ? const Color(0xFFFEE2E2)
                          : const Color(0xFFFFF5EB),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _isAlertActive
                            ? const Color(0xFFFCA5A5)
                            : AppTheme.softBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isAlertActive
                              ? Icons.warning_rounded
                              : Icons.verified_user_rounded,
                          color: _isAlertActive
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF15803D),
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isAlertActive ? 'ALERT ACTIVE' : 'STANDBY',
                          style: AppTypography.labelSmall(
                            color: _isAlertActive
                                ? const Color(0xFFB91C1C)
                                : const Color(0xFF15803D),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 2. TITLE & SUBTITLE
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      "You're Not Alone",
                      style: AppTypography.headingLarge(color: AppTheme.darkNavy),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.shield_rounded,
                    color: Color(0xFF475569),
                    size: 22,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Sends an alert with your live location to the Travel Buddy team. In immediate danger, call 112 first.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall(height: 1.4, color: AppTheme.slateText),
                ),
              ),

              const SizedBox(height: 18),

              // 3. CLICKABLE CENTRAL PULSING SOS BUTTON
              GestureDetector(
                onTap: _onSosPressed,
                child: ScaleTransition(
                  scale: _isAlertActive
                      ? _pulseAnimation
                      : const AlwaysStoppedAnimation(1.0),
                  child: SizedBox(
                    width: 210,
                    height: 210,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer soft halo
                        Container(
                          width: 210,
                          height: 210,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (_isAlertActive
                                    ? const Color(0xFFEF4444)
                                    : const Color(0xFFFF5E36))
                                .withValues(alpha: _isAlertActive ? 0.14 : 0.08),
                          ),
                        ),
                        // Middle halo
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (_isAlertActive
                                    ? const Color(0xFFEF4444)
                                    : const Color(0xFFFF5E36))
                                .withValues(alpha: _isAlertActive ? 0.24 : 0.15),
                          ),
                        ),
                        // Core Red SOS Button
                        Container(
                          width: 148,
                          height: 148,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF5232), Color(0xFFB91C1C)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.45),
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFDC2626)
                                    .withValues(alpha: 0.45),
                                blurRadius: 22,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.warning_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'SOS',
                                style: AppTypography.headingLarge(
                                  color: Colors.white,
                                  letterSpacing: 1.8,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7F1D1D)
                                      .withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _sos.isCancelling
                                      ? 'CANCELLING...'
                                      : _isAlertActive
                                          ? 'TAP TO CANCEL'
                                          : 'TAP FOR SOS',
                                  style: AppTypography.labelSmall(
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 4. STATUS BANNER PILL
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: _isAlertActive
                      ? const Color(0xFFFEE2E2)
                      : const Color(0xFFFFF5EB),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: _isAlertActive
                        ? const Color(0xFFFCA5A5)
                        : AppTheme.softBorder,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.rss_feed_rounded,
                      size: 16,
                      color: _isAlertActive
                          ? const Color(0xFFB91C1C)
                          : AppTheme.primaryOrange,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: AppTypography.label(
                            color: _isAlertActive
                                ? const Color(0xFF991B1B)
                                : AppTheme.darkNavy,
                          ),
                          children: [
                            TextSpan(
                              text: switch (_sos.phase) {
                                SosPhase.idle => 'SOS READY • ',
                                SosPhase.sending => _sos.lastSendFailed
                                    ? 'NOT SENT YET • '
                                    : 'SENDING ALERT • ',
                                SosPhase.sent => 'ALERT SENT • ',
                                SosPhase.acknowledged => 'SEEN BY OUR TEAM • ',
                                SosPhase.resolved => 'CLOSED BY OUR TEAM • ',
                              },
                            ),
                            TextSpan(
                              text: _isAlertActive
                                  ? _locationSummary
                                  : 'Tap SOS to alert our team',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // 5. INCIDENT & TELEMETRY CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBF7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.softBorder),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFDC9566).withValues(alpha: 0.10),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Row 1: Incident ID
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.description_rounded,
                            color: Color(0xFFDC2626),
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _sos.code == null ? 'SOS Alert' : 'Alert ${_sos.code}',
                                style: AppTypography.itemTitle(color: AppTheme.darkNavy),
                              ),
                              Text(
                                switch (_sos.phase) {
                                  SosPhase.idle => 'No alert sent',
                                  SosPhase.sending => _sos.lastSendFailed
                                      ? 'Not sent yet, trying again'
                                      : 'Sending to our team',
                                  SosPhase.sent => 'Waiting for our team',
                                  SosPhase.acknowledged => 'Our team is on it',
                                  SosPhase.resolved => 'Closed by our team',
                                },
                                style: AppTypography.label(color: AppTheme.slateText),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _isDelivered
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isDelivered
                                    ? Icons.check_circle_rounded
                                    : Icons.shield_outlined,
                                size: 13,
                                color: _isDelivered
                                    ? const Color(0xFF15803D)
                                    : AppTheme.slateText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isDelivered
                                    ? 'RECEIVED'
                                    : _isAlertActive
                                        ? 'SENDING'
                                        : 'READY',
                                style: AppTypography.labelSmall(
                                  color: _isDelivered
                                      ? const Color(0xFF15803D)
                                      : AppTheme.slateText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1, color: AppTheme.softBorder),
                    ),

                    // Row 2: Travel Buddy team
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.cloud_upload_rounded,
                            color: Color(0xFF16A34A),
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Travel Buddy Team',
                                style: AppTypography.itemTitle(color: AppTheme.darkNavy),
                              ),
                              Text(
                                'User: $userName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption(color: AppTheme.slateText),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          switch (_sos.phase) {
                            SosPhase.idle => '',
                            SosPhase.sending =>
                              _sos.lastSendFailed ? 'Retrying' : 'Sending',
                            SosPhase.sent => 'Delivered ✓',
                            SosPhase.acknowledged => 'Seen ✓',
                            SosPhase.resolved => 'Closed',
                          },
                          style: AppTypography.label(
                            color: _isDelivered
                                ? const Color(0xFF16A34A)
                                : AppTheme.slateText,
                          ),
                        ),
                      ],
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1, color: AppTheme.softBorder),
                    ),

                    // Row 3: Live GPS
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFECE0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: AppTheme.primaryOrange,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _coordinates,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.itemTitleSmall(
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              Text(
                                _locationDetail,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption(color: AppTheme.slateText),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (_locationActionLabel case final label?)
                        GestureDetector(
                          onTap: _onLocationAction,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEDE0),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFFED7AA)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.sensors_rounded,
                                  size: 13,
                                  color: Color(0xFFC2410C),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  label,
                                  style: AppTypography.buttonSmall(
                                    color: const Color(0xFFC2410C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // 6. EMERGENCY NUMBER CARD
              GestureDetector(
                onTap: _callEmergencyNumber,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBF7),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.softBorder),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFDC9566).withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFECE0),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.call_rounded,
                          color: AppTheme.primaryOrange,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Call Emergency Services',
                              style: AppTypography.itemTitle(color: AppTheme.darkNavy),
                            ),
                            Text(
                              'Police, fire and ambulance',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption(color: AppTheme.slateText),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFDEC7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '112',
                          style: AppTypography.label(color: const Color(0xFF9A3412)),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.slateText,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 7. BOTTOM RED EMERGENCY BANNER
              GestureDetector(
                onTap: () {
                  if (_isAlertActive) {
                    _showAlertDialog();
                  } else {
                    _triggerAlert();
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE53935), Color(0xFFB91C1C)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isDelivered
                                  ? 'SOS EMERGENCY ALERT SENT!'
                                  : _isAlertActive
                                      ? 'SENDING EMERGENCY SOS...'
                                      : 'TAP TO SEND EMERGENCY SOS!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.itemTitle(
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isAlertActive
                                  ? _locationSummary
                                  : 'Sounds an alert & shares your location.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption(
                                color: Colors.white.withValues(alpha: 0.90),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
