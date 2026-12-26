import 'package:flutter/material.dart';
import '../models/traveller_registration_data.dart';
import '../models/trip_booking.dart';
import '../models/trip_cart_item.dart';
import '../services/booking_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/app_image.dart';
import 'traveller_booking_step4_confirmed.dart';

class TravellerPaymentScreen extends StatefulWidget {
  final TripCartItem item;
  final TravellerRegistrationData registrationData;
  final int finalAmount;
  final List<String> selectedAddons;
  final BookingContact contact;

  const TravellerPaymentScreen({
    super.key,
    required this.item,
    required this.registrationData,
    required this.finalAmount,
    required this.selectedAddons,
    required this.contact,
  });

  @override
  State<TravellerPaymentScreen> createState() => _TravellerPaymentScreenState();
}

class _TravellerPaymentScreenState extends State<TravellerPaymentScreen> {
  final TextEditingController _promoCtrl = TextEditingController();
  int _discount = 0;
  String? _appliedCode;
  // Kept for the life of the screen, so paying again never books twice.
  final String _bookingId = newUuid();
  bool _saving = false;
  int _selectedMethod = 0; // 0 = UPI, 1 = Card, 2 = Net Banking, 3 = Wallets

  final List<String> _methodNames = const [
    'UPI',
    'Credit / Debit Card',
    'Net Banking',
    'Wallet',
  ];

  int get _payableAmount {
    final res = widget.finalAmount - _discount;
    return res > 0 ? res : 0;
  }

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promoCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;

    int disc = 0;
    if (code == 'VIZAG10') {
      disc = (widget.finalAmount * 0.10).round();
    } else if (code == 'WELCOME' || code == 'BUDDY100') {
      disc = 100;
    } else {
      disc = 50;
    }

    setState(() {
      _discount = disc;
      _appliedCode = code;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Promo "$code" applied! Saved ₹$disc',
          style: AppTypography.notification(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF15803D),
      ),
    );
  }

  void _showBookingSummaryDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFFBF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          widget.item.title,
          style: AppTypography.sectionTitle(),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Date: ${widget.item.dateLabel} • ${widget.item.timeslot}',
              style: AppTypography.bodySmall(color: AppTheme.darkNavy),
            ),
            const SizedBox(height: 6),
            Text(
              'Guests: ${widget.item.guestSummary}',
              style: AppTypography.bodySmall(color: AppTheme.darkNavy),
            ),
            if (widget.selectedAddons.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Add-ons: ${widget.selectedAddons.join(', ')}',
                style: AppTypography.bodySmall(color: AppTheme.slateText),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'Total Payable: ₹$_payableAmount',
              style: AppTypography.price(color: AppTheme.primaryRed),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close',
                style: AppTypography.button(color: AppTheme.primaryOrange)),
          ),
        ],
      ),
    );
  }

  static String? _day(DateTime? date) => date == null
      ? null
      : '${date.year}-${'${date.month}'.padLeft(2, '0')}-'
          '${'${date.day}'.padLeft(2, '0')}';

  // There is no payment gateway yet, so no money is taken here and the server
  // records the booking as "not collected". Charge the traveller, and check it
  // on the server, before saving the booking as paid.
  Future<void> _paySecurely() async {
    if (_saving) return;
    setState(() => _saving = true);
    final item = widget.item;
    final contact = widget.contact;
    final method = _methodNames[_selectedMethod];
    final TripBooking booking;
    try {
      booking = await BookingService.instance.create({
        'id': _bookingId,
        'contact_name': contact.name,
        'contact_email': contact.email,
        'contact_phone': contact.phone,
        // Banner titles are written over two lines.
        'title': item.title.replaceAll('\n', ' '),
        'subtitle': item.subtitle.replaceAll('\n', ' '),
        'image': item.imagePath,
        'date_label': item.dateLabel,
        'start_date': _day(item.startDate),
        'end_date': _day(item.endDate),
        'timeslot': item.timeslot,
        'adults': item.adults,
        'children': item.children,
        'infants': item.infants,
        'travellers': [
          for (final t in contact.travellers) {'type': t.type, 'name': t.name},
        ],
        'addons': widget.selectedAddons,
        'amount': widget.finalAmount,
        'discount': widget.finalAmount - _payableAmount,
        'promo_code': _appliedCode,
        'payment_method': method,
      });
    } catch (error) {
      debugPrint('Booking could not be saved: $error');
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your trip is not booked yet. Check your connection and try again.',
            style: AppTypography.notification(color: Colors.white),
          ),
          backgroundColor: AppTheme.primaryRed,
        ),
      );
      return;
    }
    // Remove item from cart upon completing payment
    TripCartStore.instance.removeItem(item.id);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TravellerBookingConfirmedScreen(
          item: item,
          registrationData: widget.registrationData,
          bookingCode: booking.code,
          paidAmount: booking.total,
          paymentMethod: method,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      backgroundColor: const Color(0xFFFAEEE2),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // TOP APP BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBF7),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.softBorder),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFDC9566).withValues(alpha: 0.12),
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
                  Text(
                    'Payment',
                    style: AppTypography.sectionTitle(color: AppTheme.darkNavy),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            // SCROLLABLE BODY
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: Column(
                  children: [
                    // 1. BOOKING SUMMARY CARD
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: _cardDecoration(),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: AppImage(
                                  item.imagePath,
                                  width: 108,
                                  height: 84,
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
                                      style: AppTypography.cardTitle(
                                        color: AppTheme.darkNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on_rounded,
                                            size: 13,
                                            color: AppTheme.primaryOrange),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            item.subtitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.caption(
                                              color: AppTheme.slateText,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today_rounded,
                                            size: 13,
                                            color: AppTheme.primaryOrange),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${item.dateLabel} • ${item.timeslot}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.caption(
                                              color: AppTheme.darkNavy,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.people_outline_rounded,
                                            size: 14,
                                            color: AppTheme.primaryOrange),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            item.guestSummary,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.caption(
                                              color: AppTheme.darkNavy,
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
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '₹$_payableAmount',
                                style: AppTypography.priceLarge(color: AppTheme.primaryRed),
                              ),
                              GestureDetector(
                                onTap: _showBookingSummaryDialog,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF1E6),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: const Color(0xFFFAD7BF)),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        'View Details',
                                        style: AppTypography.buttonSmall(
                                          color: AppTheme.primaryRed,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      const Icon(Icons.chevron_right_rounded,
                                          size: 16, color: AppTheme.primaryRed),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 2. APPLY PROMO CODE CARD
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: _cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryOrange,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.percent_rounded,
                                    color: Colors.white, size: 15),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Apply Promo Code',
                                    style: AppTypography.cardTitle(
                                      color: AppTheme.darkNavy,
                                    ),
                                  ),
                                  Text(
                                    _appliedCode != null
                                        ? 'Applied $_appliedCode (Saved ₹$_discount)'
                                        : 'Try VIZAG10 or BUDDY100 for instant off.',
                                    style: AppTypography.caption(
                                      color: _appliedCode != null
                                          ? const Color(0xFF15803D)
                                          : AppTheme.slateText,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppTheme.inputBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border:
                                        Border.all(color: AppTheme.softBorder),
                                  ),
                                  child: TextField(
                                    controller: _promoCtrl,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    style: AppTypography.input(color: AppTheme.darkNavy),
                                    decoration: InputDecoration(
                                      hintText: 'Enter promo code',
                                      hintStyle: AppTypography.input(
                                        color: AppTheme.slateText,
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.local_offer_outlined,
                                        size: 17,
                                        color: AppTheme.slateText,
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: _applyPromo,
                                child: Container(
                                  height: 44,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFE4D3),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Apply',
                                      style: AppTypography.button(color: AppTheme.primaryRed),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 3. SELECT PAYMENT METHOD CARD
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: _cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryOrange,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.credit_card_rounded,
                                    color: Colors.white, size: 15),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Select Payment Method',
                                      style: AppTypography.sectionTitle(color: AppTheme.darkNavy),
                                    ),
                                    Text(
                                      'Choose a secure and convenient payment option.',
                                      style: AppTypography.caption(
                                        color: AppTheme.slateText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Method 0: UPI
                          _buildMethodCard(
                            index: 0,
                            icon: Icons.bolt_rounded,
                            iconColor: const Color(0xFF2563EB),
                            title: 'UPI (Google Pay, PhonePe, etc.)',
                            subtitle: 'Pay securely using any UPI app.',
                            extra: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: const [
                                _MiniPayBadge('GPay', Color(0xFF2563EB)),
                                _MiniPayBadge('PhonePe', Color(0xFF6D28D9)),
                                _MiniPayBadge('Paytm', Color(0xFF0284C7)),
                                _MiniPayBadge('Amazon Pay', Color(0xFF1F2937)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Method 1: Credit / Debit Card
                          _buildMethodCard(
                            index: 1,
                            icon: Icons.credit_card_rounded,
                            iconColor: AppTheme.darkNavy,
                            title: 'Credit / Debit Card',
                            subtitle: 'Visa, MasterCard, RuPay and more.',
                          ),
                          const SizedBox(height: 8),

                          // Method 2: Net Banking
                          _buildMethodCard(
                            index: 2,
                            icon: Icons.account_balance_rounded,
                            iconColor: AppTheme.darkNavy,
                            title: 'Net Banking',
                            subtitle: 'All major banks supported.',
                          ),
                          const SizedBox(height: 8),

                          // Method 3: Wallets
                          _buildMethodCard(
                            index: 3,
                            icon: Icons.account_balance_wallet_outlined,
                            iconColor: AppTheme.darkNavy,
                            title: 'Wallets (Paytm, Amazon Pay, etc.)',
                            subtitle: 'Use your preferred wallet.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // BOTTOM PAY SECURELY BAR
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(context).padding.bottom + 12,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF7),
          border: const Border(top: BorderSide(color: AppTheme.softBorder)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFDC9566).withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Amount',
                  style: AppTypography.label(color: AppTheme.slateText),
                ),
                Text(
                  '₹$_payableAmount',
                  style: AppTypography.priceLarge(color: AppTheme.primaryRed, height: 1.1),
                ),
              ],
            ),
            const Spacer(),
            GestureDetector(
              onTap: _paySecurely,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 26),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryRed.withValues(alpha: 0.30),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_saving)
                      const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    else
                      const Icon(Icons.lock_outline_rounded,
                          color: Colors.white, size: 17),
                    const SizedBox(width: 7),
                    Text(
                      _saving ? 'Booking...' : 'Pay Securely',
                      style: AppTypography.buttonLarge(color: Colors.white),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodCard({
    required int index,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? extra,
  }) {
    final selected = _selectedMethod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF5EE) : AppTheme.inputBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.primaryOrange : AppTheme.softBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.itemTitle(color: AppTheme.darkNavy),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.caption(color: AppTheme.slateText),
                  ),
                  if (extra != null) ...[
                    const SizedBox(height: 7),
                    extra,
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppTheme.primaryOrange
                      : AppTheme.slateText.withValues(alpha: 0.5),
                  width: selected ? 2 : 1.5,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryOrange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: const Color(0xFFFFFBF7),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppTheme.softBorder),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFDC9566).withValues(alpha: 0.09),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}

class _MiniPayBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniPayBadge(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall(color: color),
      ),
    );
  }
}
