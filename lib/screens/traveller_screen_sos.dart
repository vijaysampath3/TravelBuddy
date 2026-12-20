import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/traveller_registration_data.dart';
import '../theme/app_theme.dart';

class TravellerSosScreen extends StatefulWidget {
  final TravellerRegistrationData data;
  final VoidCallback? onBackToHome;

  const TravellerSosScreen({
    super.key,
    required this.data,
    this.onBackToHome,
  });

  @override
  State<TravellerSosScreen> createState() => _TravellerSosScreenState();
}

class _TravellerSosScreenState extends State<TravellerSosScreen>
    with SingleTickerProviderStateMixin {
  static const MethodChannel _sosChannel = MethodChannel('travelbuddy/sos_sound');

  bool _isAlertActive = false;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  Timer? _soundRepeatTimer;

  @override
  void initState() {
    super.initState();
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

  void _onSosPressed() {
    if (_isAlertActive) {
      _cancelAlert();
    } else {
      _triggerAlert();
    }
  }

  void _triggerAlert() {
    setState(() => _isAlertActive = true);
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

    _showHelpArrivingDialog();
  }

  void _cancelAlert() {
    _soundRepeatTimer?.cancel();
    _stopEmergencySound();
    HapticFeedback.mediumImpact();
    setState(() => _isAlertActive = false);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Emergency SOS Alert Cancelled',
          style: AppTheme.sans(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.darkNavy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.only(bottom: 100, left: 32, right: 32),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showHelpArrivingDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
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
                'Help is Arriving!',
                textAlign: TextAlign.center,
                style: AppTheme.serif(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFB91C1C),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your SOS alert (#INC-714338) has been dispatched to the Main Emergency Server. Live GPS & 3 nearby verified Local Buddies in Vizag have been notified.',
                textAlign: TextAlign.center,
                style: AppTheme.sans(
                  fontSize: 13,
                  height: 1.45,
                  color: AppTheme.darkNavy,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.verified_rounded, color: Color(0xFF15803D), size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Live GPS Stream Active • ETA ~4 mins',
                        style: AppTheme.sans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF15803D),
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
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Connecting to Emergency Helpline 112...',
                              style: AppTheme.sans(color: Colors.white),
                            ),
                            backgroundColor: const Color(0xFFDC2626),
                            behavior: SnackBarBehavior.floating,
                            margin: const EdgeInsets.only(bottom: 100, left: 32, right: 32),
                          ),
                        );
                      },
                      icon: const Icon(Icons.call_rounded, color: Color(0xFFDC2626), size: 18),
                      label: Text(
                        'Call 112',
                        style: AppTheme.sans(
                          color: const Color(0xFFDC2626),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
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
                        style: AppTheme.sans(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.data.fullName.isNotEmpty
        ? widget.data.fullName
        : 'Elena Rostova';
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
                      style: AppTheme.serif(
                        fontSize: 18.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFB91C1C),
                      ),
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
                          style: AppTheme.sans(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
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
                  Text(
                    "You're Not Alone",
                    style: AppTheme.serif(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkNavy,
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
                  'Instant emergency server dispatch, live GPS broadcasting & optional nearby Local Buddy response in Vizag.',
                  textAlign: TextAlign.center,
                  style: AppTheme.sans(
                    fontSize: 12,
                    height: 1.4,
                    color: AppTheme.slateText,
                  ),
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
                                style: AppTheme.sans(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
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
                                  _isAlertActive ? 'TAP TO CANCEL' : 'TAP FOR SOS',
                                  style: AppTheme.sans(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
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
                          style: AppTheme.sans(
                            fontSize: 11,
                            color: _isAlertActive
                                ? const Color(0xFF991B1B)
                                : AppTheme.darkNavy,
                          ),
                          children: [
                            TextSpan(
                              text: _isAlertActive
                                  ? 'EMERGENCY ALERT SENT • '
                                  : '24/7 SAFETY READY • ',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            TextSpan(
                              text: _isAlertActive
                                  ? 'Live GPS location stream active'
                                  : 'Tap SOS for instant dispatch',
                              style: const TextStyle(fontWeight: FontWeight.w500),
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
                                'Incident #INC-714338',
                                style: AppTheme.sans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              Text(
                                _isAlertActive
                                    ? 'Reported just now'
                                    : 'Standby • Pre-registered',
                                style: AppTheme.sans(
                                  fontSize: 11,
                                  color: AppTheme.slateText,
                                ),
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
                            color: _isAlertActive
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isAlertActive
                                    ? Icons.check_circle_rounded
                                    : Icons.shield_outlined,
                                size: 13,
                                color: _isAlertActive
                                    ? const Color(0xFF15803D)
                                    : AppTheme.slateText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isAlertActive ? 'SERVER CONFIRMED' : 'READY',
                                style: AppTheme.sans(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: _isAlertActive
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

                    // Row 2: Main Emergency Server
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
                                'Main Emergency Server',
                                style: AppTheme.sans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              Text(
                                _isAlertActive
                                    ? 'User: $userName • Dispatched'
                                    : 'User: $userName • Connected',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.sans(
                                  fontSize: 11,
                                  color: AppTheme.slateText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _isAlertActive ? 'Delivered ✓' : 'Online ✓',
                          style: AppTheme.sans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF16A34A),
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
                                'Live GPS: 17.7102° N, 83.3184° E',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.sans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              Text(
                                'Updated just now • Accuracy: ±3.2m',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.sans(
                                  fontSize: 10.5,
                                  color: AppTheme.slateText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Live GPS tracking active: 17.7102° N, 83.3184° E (Visakhapatnam)',
                                  style: AppTheme.sans(color: Colors.white),
                                ),
                                backgroundColor: AppTheme.darkNavy,
                                behavior: SnackBarBehavior.floating,
                                margin: const EdgeInsets.only(bottom: 100, left: 24, right: 24),
                              ),
                            );
                          },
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
                                  'Track Live',
                                  style: AppTheme.sans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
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

              // 6. NEARBY SUPPORT CARD
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '3 verified Local Buddies within 1.5 km notified!',
                        style: AppTheme.sans(color: Colors.white),
                      ),
                      backgroundColor: AppTheme.darkNavy,
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.only(bottom: 100, left: 24, right: 24),
                    ),
                  );
                },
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
                          Icons.people_alt_rounded,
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
                              'Nearby Support',
                              style: AppTheme.sans(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkNavy,
                              ),
                            ),
                            Text(
                              _isAlertActive
                                  ? 'Local Buddies in your area are being notified.'
                                  : '3 verified Local Buddies available nearby.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.sans(
                                fontSize: 11,
                                color: AppTheme.slateText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFDEC7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '3',
                          style: AppTheme.sans(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF9A3412),
                          ),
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
                    _showHelpArrivingDialog();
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
                              _isAlertActive
                                  ? 'SOS EMERGENCY ALERT SENT!'
                                  : 'TAP TO SEND EMERGENCY SOS!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.sans(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isAlertActive
                                  ? 'Main server notified & live GPS active.'
                                  : 'Sounds alert & notifies emergency server.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.sans(
                                fontSize: 11,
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
