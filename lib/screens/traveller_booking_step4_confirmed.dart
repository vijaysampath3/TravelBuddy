import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/traveller_registration_data.dart';
import '../models/trip_cart_item.dart';
import '../theme/app_theme.dart';

class TravellerBookingConfirmedScreen extends StatelessWidget {
  final TripCartItem item;
  final TravellerRegistrationData registrationData;
  final int paidAmount;
  final String paymentMethod;

  const TravellerBookingConfirmedScreen({
    super.key,
    required this.item,
    required this.registrationData,
    required this.paidAmount,
    required this.paymentMethod,
  });

  void _returnToHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showBookingPass(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFFBF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.confirmation_number_rounded,
                color: AppTheme.primaryOrange),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'E-Ticket #TB-849201',
                style: AppTheme.serif(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: AppTheme.serif(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.subtitle,
              style: AppTheme.sans(fontSize: 12, color: AppTheme.slateText),
            ),
            const Divider(height: 20, color: AppTheme.softBorder),
            Text(
              'Date & Slot: ${item.dateLabel} • ${item.timeslot}',
              style: AppTheme.sans(fontSize: 12.5, color: AppTheme.darkNavy),
            ),
            const SizedBox(height: 4),
            Text(
              'Guests: ${item.guestSummary}',
              style: AppTheme.sans(fontSize: 12.5, color: AppTheme.darkNavy),
            ),
            const SizedBox(height: 4),
            Text(
              'Amount Paid: ₹$paidAmount ($paymentMethod)',
              style: AppTheme.sans(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF15803D),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryOrange,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text('Done',
                style: AppTheme.sans(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _shareTrip(BuildContext context, String channel) {
    Clipboard.setData(
      ClipboardData(
        text:
            'Just booked ${item.title} (${item.dateLabel} • ${item.timeslot}) on Travel Buddy!',
      ),
    );
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booking details copied to share on $channel!',
          style: AppTheme.sans(color: Colors.white),
        ),
        backgroundColor: AppTheme.darkNavy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFFAEEE2),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.only(bottom: bottomPad + 24),
        child: Column(
          children: [
            // 1. CELEBRATION HERO BANNER
            Stack(
              clipBehavior: Clip.none,
              children: [
                SizedBox(
                  height: 235 + topPad * 0.4,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/duration_header_clean.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.15),
                              Colors.transparent,
                              const Color(0xFFFAEEE2).withValues(alpha: 0.72),
                              const Color(0xFFFAEEE2),
                            ],
                            stops: const [0.0, 0.45, 0.85, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Back button
                Positioned(
                  top: topPad + 10,
                  left: 16,
                  child: GestureDetector(
                    onTap: () => _returnToHome(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBF7),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppTheme.primaryOrange,
                        size: 20,
                      ),
                    ),
                  ),
                ),

                // Green Check + Mascot Celebration Centerpiece
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 10,
                  child: Column(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF4CAF50)
                                  .withValues(alpha: 0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFDC9566)
                                  .withValues(alpha: 0.30),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/ai_avatar.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.smart_toy_rounded,
                              color: AppTheme.primaryOrange,
                              size: 44,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // 2. HEADING & SUBTITLE
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    'Booking Confirmed!',
                    textAlign: TextAlign.center,
                    style: AppTheme.serif(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your trip to ${item.title} is all set with your AI Buddy.',
                    textAlign: TextAlign.center,
                    style: AppTheme.sans(
                      fontSize: 13.5,
                      color: const Color(0xFF5A524B),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // 3. CONFIRMED BOOKING SUMMARY CARD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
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
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            item.imagePath,
                            width: 102,
                            height: 68,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.serif(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_rounded,
                                      size: 13, color: AppTheme.primaryOrange),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      item.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.sans(
                                        fontSize: 11.5,
                                        color: AppTheme.slateText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: AppTheme.softBorder),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 15, color: AppTheme.primaryOrange),
                        const SizedBox(width: 8),
                        Text(
                          '${item.dateLabel} • ${item.timeslot}',
                          style: AppTheme.sans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.people_outline_rounded,
                            size: 16, color: AppTheme.primaryOrange),
                        const SizedBox(width: 8),
                        Text(
                          item.guestSummary,
                          style: AppTheme.sans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_outlined,
                            size: 16, color: AppTheme.primaryOrange),
                        const SizedBox(width: 8),
                        Text(
                          '₹$paidAmount',
                          style: AppTheme.sans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Paid via $paymentMethod',
                          style: AppTheme.sans(
                            fontSize: 11.5,
                            color: AppTheme.slateText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // 4. VIEW BOOKING BUTTON
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () => _showBookingPass(context),
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryRed.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'View Booking',
                        style: AppTheme.sans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 5. PLAN ANOTHER TRIP BUTTON
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () => _returnToHome(context),
                child: Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBF7),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: AppTheme.primaryOrange.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Plan Another Trip',
                        style: AppTheme.sans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryRed,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded,
                          color: AppTheme.primaryRed, size: 17),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 6. SHARE THIS TRIP CARD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBF7),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.softBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Share this trip',
                            style: AppTheme.serif(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkNavy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Let your friends know about your adventure!',
                            style: AppTheme.sans(
                              fontSize: 10.5,
                              color: AppTheme.slateText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _shareCircle(
                      color: const Color(0xFF25D366),
                      icon: Icons.chat_rounded,
                      onTap: () => _shareTrip(context, 'WhatsApp'),
                    ),
                    const SizedBox(width: 8),
                    _shareCircle(
                      color: const Color(0xFFE1306C),
                      icon: Icons.camera_alt_rounded,
                      onTap: () => _shareTrip(context, 'Instagram'),
                    ),
                    const SizedBox(width: 8),
                    _shareCircle(
                      color: const Color(0xFFEFF6FF),
                      icon: Icons.ios_share_rounded,
                      iconColor: const Color(0xFF2563EB),
                      onTap: () => _shareTrip(context, 'Share'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shareCircle({
    required Color color,
    required IconData icon,
    Color iconColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 17),
      ),
    );
  }
}
