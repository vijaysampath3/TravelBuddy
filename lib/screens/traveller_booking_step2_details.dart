import 'package:flutter/material.dart';
import '../models/traveller_registration_data.dart';
import '../models/trip_cart_item.dart';
import '../theme/app_theme.dart';
import 'traveller_booking_step3_payment.dart';

class TravellerDetailsBookingScreen extends StatefulWidget {
  final TripCartItem item;
  final TravellerRegistrationData registrationData;
  final int finalAmount;
  final List<String> selectedAddons;

  const TravellerDetailsBookingScreen({
    super.key,
    required this.item,
    required this.registrationData,
    required this.finalAmount,
    required this.selectedAddons,
  });

  @override
  State<TravellerDetailsBookingScreen> createState() =>
      _TravellerDetailsBookingScreenState();
}

class _TravellerDetailsBookingScreenState
    extends State<TravellerDetailsBookingScreen> {
  late final TextEditingController _contactNameCtrl;
  late final TextEditingController _contactEmailCtrl;
  late final TextEditingController _contactPhoneCtrl;
  late String _countryCode;

  late final List<_TravellerFormEntry> _travellers;

  @override
  void initState() {
    super.initState();
    final reg = widget.registrationData;
    _contactNameCtrl = TextEditingController(
      text: reg.fullName.isNotEmpty ? reg.fullName : 'Arjun Mehta',
    );
    _contactEmailCtrl = TextEditingController(
      text: reg.email.isNotEmpty ? reg.email : 'arjun.mehta@example.com',
    );
    _contactPhoneCtrl = TextEditingController(
      text: reg.phoneNumber.isNotEmpty ? reg.phoneNumber : '98765 43210',
    );
    _countryCode = reg.countryCode.isNotEmpty ? reg.countryCode : '+91';

    _travellers = [];
    for (int i = 0; i < widget.item.adults; i++) {
      _travellers.add(_TravellerFormEntry(
        label: 'Adult ${i + 1}',
        title: i == 0 ? 'Mr' : 'Ms',
        firstName: i == 0 ? 'Rohan' : 'Ananya',
        lastName: i == 0 ? 'Kapoor' : 'Singh',
        dob: i == 0 ? DateTime(1992, 8, 12) : DateTime(1995, 2, 24),
      ));
    }
    for (int i = 0; i < widget.item.children; i++) {
      _travellers.add(_TravellerFormEntry(
        label: 'Child ${i + 1}',
        title: 'Ms',
        firstName: 'Aarav',
        lastName: 'Mehta',
        dob: DateTime(2017, 6, 10),
      ));
    }
    for (int i = 0; i < widget.item.infants; i++) {
      _travellers.add(_TravellerFormEntry(
        label: 'Infant ${i + 1}',
        title: 'Ms',
        firstName: 'Diya',
        lastName: 'Mehta',
        dob: DateTime(2024, 3, 5),
      ));
    }
    if (_travellers.isEmpty) {
      _travellers.add(_TravellerFormEntry(
        label: 'Adult 1',
        title: 'Mr',
        firstName: 'Rohan',
        lastName: 'Kapoor',
        dob: DateTime(1992, 8, 12),
      ));
    }
  }

  @override
  void dispose() {
    _contactNameCtrl.dispose();
    _contactEmailCtrl.dispose();
    _contactPhoneCtrl.dispose();
    for (final t in _travellers) {
      t.dispose();
    }
    super.dispose();
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'Select Date of Birth';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  void _continueToPayment() {
    if (_contactNameCtrl.text.trim().isEmpty ||
        _contactEmailCtrl.text.trim().isEmpty ||
        _contactPhoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill in all required Contact Information fields.',
            style: AppTheme.sans(color: Colors.white),
          ),
          backgroundColor: AppTheme.primaryRed,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TravellerPaymentScreen(
          item: widget.item,
          registrationData: widget.registrationData,
          finalAmount: widget.finalAmount,
          selectedAddons: widget.selectedAddons,
          contactName: _contactNameCtrl.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    'Traveller Details',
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

            // SCROLLABLE FORM
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. CONTACT INFORMATION CARD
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
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Contact Information',
                                style: AppTheme.serif(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _buildInlineRow(
                            label: 'Full Name *',
                            controller: _contactNameCtrl,
                            icon: Icons.person_outline_rounded,
                          ),
                          const SizedBox(height: 10),
                          _buildInlineRow(
                            label: 'Email *',
                            controller: _contactEmailCtrl,
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              SizedBox(
                                width: 102,
                                child: Text(
                                  'Mobile Number *',
                                  style: AppTheme.sans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.slateText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppTheme.inputBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border:
                                        Border.all(color: AppTheme.softBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      PopupMenuButton<String>(
                                        onSelected: (v) =>
                                            setState(() => _countryCode = v),
                                        itemBuilder: (_) => const [
                                          PopupMenuItem(
                                              value: '+91', child: Text('🇮🇳 +91')),
                                          PopupMenuItem(
                                              value: '+1', child: Text('🇺🇸 +1')),
                                          PopupMenuItem(
                                              value: '+44', child: Text('🇬🇧 +44')),
                                        ],
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8),
                                          child: Row(
                                            children: [
                                              Text(
                                                _countryCode == '+91'
                                                    ? '🇮🇳'
                                                    : _countryCode == '+1'
                                                        ? '🇺🇸'
                                                        : '🇬🇧',
                                                style:
                                                    const TextStyle(fontSize: 14),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                _countryCode,
                                                style: AppTheme.sans(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.darkNavy,
                                                ),
                                              ),
                                              const Icon(
                                                Icons.keyboard_arrow_down_rounded,
                                                size: 16,
                                                color: AppTheme.slateText,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 1,
                                        height: 22,
                                        color: AppTheme.softBorder,
                                      ),
                                      Expanded(
                                        child: TextField(
                                          controller: _contactPhoneCtrl,
                                          keyboardType: TextInputType.phone,
                                          style: AppTheme.sans(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.darkNavy,
                                          ),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            isDense: true,
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                    horizontal: 10),
                                          ),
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

                    const SizedBox(height: 16),

                    // 2. TRAVELLERS SECTION
                    Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryOrange,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.groups_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Travellers',
                          style: AppTheme.serif(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    for (int i = 0; i < _travellers.length; i++) ...[
                      _buildTravellerCard(_travellers[i]),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // BOTTOM CONTINUE TO PAYMENT BUTTON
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
        child: GestureDetector(
          onTap: _continueToPayment,
          child: Container(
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
                  'Continue to Payment',
                  style: AppTheme.sans(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInlineRow({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 102,
          child: Text(
            label,
            style: AppTheme.sans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.slateText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.softBorder),
            ),
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: AppTheme.sans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.darkNavy,
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(icon, size: 17, color: AppTheme.slateText),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTravellerCard(_TravellerFormEntry entry) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppTheme.primaryOrange,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 15,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                entry.label,
                style: AppTheme.serif(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  setState(() {
                    entry.firstCtrl.clear();
                    entry.lastCtrl.clear();
                  });
                },
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.primaryRed,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Dropdown
              SizedBox(
                width: 72,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Title',
                      style: AppTheme.sans(
                        fontSize: 11,
                        color: AppTheme.slateText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.inputBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.softBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: entry.title,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded,
                              size: 16),
                          style: AppTheme.sans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkNavy,
                          ),
                          items: ['Mr', 'Ms', 'Mrs', 'Dr']
                              .map((t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => entry.title = v);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // First Name
              Expanded(
                child: _buildCompactField('First Name *', entry.firstCtrl),
              ),
              const SizedBox(width: 8),
              // Last Name
              Expanded(
                child: _buildCompactField('Last Name *', entry.lastCtrl),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Date of Birth',
            style: AppTheme.sans(fontSize: 11, color: AppTheme.slateText),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: entry.dob ?? DateTime(1995, 1, 1),
                firstDate: DateTime(1930),
                lastDate: DateTime.now(),
              );
              if (picked != null && mounted) {
                setState(() => entry.dob = picked);
              }
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: AppTheme.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.softBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined,
                      size: 15, color: AppTheme.slateText),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _formatDate(entry.dob),
                      style: AppTheme.sans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.darkNavy,
                      ),
                    ),
                  ),
                  const Icon(Icons.date_range_outlined,
                      size: 16, color: AppTheme.slateText),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.sans(fontSize: 11, color: AppTheme.slateText),
        ),
        const SizedBox(height: 4),
        Container(
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.inputBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.softBorder),
          ),
          child: TextField(
            controller: controller,
            style: AppTheme.sans(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkNavy,
            ),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline_rounded,
                  size: 15, color: AppTheme.slateText),
              prefixIconConstraints: BoxConstraints(minWidth: 30),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ],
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

class _TravellerFormEntry {
  final String label;
  String title;
  final TextEditingController firstCtrl;
  final TextEditingController lastCtrl;
  DateTime? dob;

  _TravellerFormEntry({
    required this.label,
    required this.title,
    required String firstName,
    required String lastName,
    this.dob,
  })  : firstCtrl = TextEditingController(text: firstName),
        lastCtrl = TextEditingController(text: lastName);

  void dispose() {
    firstCtrl.dispose();
    lastCtrl.dispose();
  }
}
