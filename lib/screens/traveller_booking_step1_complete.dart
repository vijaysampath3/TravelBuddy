import 'package:flutter/material.dart';
import '../models/traveller_registration_data.dart';
import '../models/trip_cart_item.dart';
import '../theme/app_theme.dart';
import 'traveller_booking_step2_details.dart';

class TravellerCompleteBookingScreen extends StatefulWidget {
  final TripCartItem item;
  final TravellerRegistrationData registrationData;

  const TravellerCompleteBookingScreen({
    super.key,
    required this.item,
    required this.registrationData,
  });

  @override
  State<TravellerCompleteBookingScreen> createState() =>
      _TravellerCompleteBookingScreenState();
}

class _TravellerCompleteBookingScreenState
    extends State<TravellerCompleteBookingScreen> {
  final List<_BookingAddon> _addons = [
    _BookingAddon(
      title: 'Underwater Photography',
      description: 'Get professional underwater photos of your experience.',
      pricePerPerson: 249,
      imagePath: 'assets/images/booking_rushikonda.png',
    ),
    _BookingAddon(
      title: 'Local Guide Tour',
      description: 'Explore hidden gems with a local expert.',
      pricePerPerson: 199,
      imagePath: 'assets/images/booking_kailasagiri.png',
    ),
    _BookingAddon(
      title: 'Snorkeling Experience',
      description: 'Enjoy snorkeling with safety gear and guide.',
      pricePerPerson: 299,
      imagePath: 'assets/images/booking_yarada.png',
    ),
  ];

  bool _includeFreeGift = true;
  bool _showBreakdown = false;

  int get _paidGuestCount {
    final count = widget.item.adults + widget.item.children;
    return count > 0 ? count : 1;
  }

  int get _addonsTotal {
    int sum = 0;
    for (final a in _addons) {
      if (a.selected) {
        sum += a.pricePerPerson * _paidGuestCount;
      }
    }
    return sum;
  }

  int get _grandTotal => widget.item.totalPrice + _addonsTotal;

  List<String> get _selectedAddonNames =>
      _addons.where((a) => a.selected).map((a) => a.title).toList();

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      backgroundColor: const Color(0xFFFAEEE2),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. TOP APP BAR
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
                    'Complete Booking',
                    style: AppTheme.serif(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            // 2. SCROLLABLE CONTENT
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // BOOKING SUMMARY CARD
                    Container(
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(
                                  item.imagePath,
                                  width: 112,
                                  height: 92,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 112,
                                    height: 92,
                                    color: AppTheme.iconBoxBg,
                                  ),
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
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.darkNavy,
                                        height: 1.15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_rounded,
                                          size: 13,
                                          color: AppTheme.primaryOrange,
                                        ),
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
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_rounded,
                                          size: 13,
                                          color: AppTheme.primaryOrange,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${item.dateLabel} • ${item.timeslot}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.sans(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                              color: AppTheme.darkNavy,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.people_outline_rounded,
                                          size: 14,
                                          color: AppTheme.primaryOrange,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            item.guestSummary,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.sans(
                                              fontSize: 11.5,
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
                            children: [
                              Text(
                                '₹$_grandTotal',
                                style: AppTheme.sans(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryRed,
                                ),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () => setState(
                                    () => _showBreakdown = !_showBreakdown),
                                child: Row(
                                  children: [
                                    Text(
                                      'See details',
                                      style: AppTheme.sans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.darkNavy,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(
                                      _showBreakdown
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.keyboard_arrow_down_rounded,
                                      size: 18,
                                      color: AppTheme.darkNavy,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_showBreakdown) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(height: 1, color: AppTheme.softBorder),
                            ),
                            _breakdownRow('Base Experience (${item.guestSummary})',
                                '₹${item.totalPrice}'),
                            for (final a in _addons.where((e) => e.selected))
                              _breakdownRow(
                                '${a.title} (x$_paidGuestCount)',
                                '₹${a.pricePerPerson * _paidGuestCount}',
                              ),
                            if (_includeFreeGift)
                              _breakdownRow('Digital Travel Guide', 'Free'),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ADD-ONS SECTION
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 18,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryOrange,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Add-ons (Optional)',
                          style: AppTheme.serif(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(
                        'Enhance your experience',
                        style: AppTheme.sans(
                          fontSize: 12,
                          color: AppTheme.slateText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    for (final addon in _addons) ...[
                      _buildAddonCard(addon),
                      const SizedBox(height: 10),
                    ],

                    const SizedBox(height: 8),

                    // FREE GIFT SECTION
                    Row(
                      children: [
                        const Icon(
                          Icons.card_giftcard_rounded,
                          color: AppTheme.primaryOrange,
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Free Gift',
                          style: AppTheme.serif(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: () =>
                          setState(() => _includeFreeGift = !_includeFreeGift),
                      child: Container(
                        padding: const EdgeInsets.all(12),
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
                              width: 68,
                              height: 60,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1E6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: AppTheme.primaryOrange,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Digital Travel Guide – Visakhapatnam',
                                    style: AppTheme.serif(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.darkNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Get a detailed guide with top places, food spots and local tips.',
                                    style: AppTheme.sans(
                                      fontSize: 11,
                                      color: AppTheme.slateText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₹0',
                                    style: AppTheme.sans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryRed,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildCheckbox(_includeFreeGift),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // BOTTOM BAR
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
            Text(
              '₹$_grandTotal',
              style: AppTheme.sans(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryRed,
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => setState(() => _showBreakdown = !_showBreakdown),
              child: Row(
                children: [
                  Text(
                    'See details',
                    style: AppTheme.sans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                  Icon(
                    _showBreakdown
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_up_rounded,
                    size: 17,
                    color: AppTheme.darkNavy,
                  ),
                ],
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TravellerDetailsBookingScreen(
                      item: widget.item,
                      registrationData: widget.registrationData,
                      finalAmount: _grandTotal,
                      selectedAddons: _selectedAddonNames,
                    ),
                  ),
                );
              },
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryRed.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Continue',
                      style: AppTheme.sans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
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

  Widget _buildAddonCard(_BookingAddon addon) {
    return GestureDetector(
      onTap: () => setState(() => addon.selected = !addon.selected),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF7),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: addon.selected ? AppTheme.primaryOrange : AppTheme.softBorder,
            width: addon.selected ? 1.4 : 1,
          ),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                addon.imagePath,
                width: 82,
                height: 66,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    addon.title,
                    style: AppTheme.serif(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    addon.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.sans(
                      fontSize: 11,
                      color: AppTheme.slateText,
                    ),
                  ),
                  const SizedBox(height: 5),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '₹${addon.pricePerPerson} ',
                          style: AppTheme.sans(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryRed,
                          ),
                        ),
                        TextSpan(
                          text: 'per person',
                          style: AppTheme.sans(
                            fontSize: 11,
                            color: AppTheme.slateText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _buildCheckbox(addon.selected),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox(bool checked) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: checked ? AppTheme.primaryOrange : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: checked ? AppTheme.primaryOrange : AppTheme.slateText,
          width: 1.5,
        ),
      ),
      child: checked
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 17)
          : null,
    );
  }

  Widget _breakdownRow(String label, String price) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTheme.sans(fontSize: 12, color: AppTheme.slateText),
            ),
          ),
          Text(
            price,
            style: AppTheme.sans(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkNavy,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingAddon {
  final String title;
  final String description;
  final int pricePerPerson;
  final String imagePath;
  bool selected;

  _BookingAddon({
    required this.title,
    required this.description,
    required this.pricePerPerson,
    required this.imagePath,
    this.selected = false,
  });
}
