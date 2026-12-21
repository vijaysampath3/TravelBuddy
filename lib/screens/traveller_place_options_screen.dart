import 'package:flutter/material.dart';
import '../models/trip_cart_item.dart';
import '../models/wishlist_store.dart';
import '../theme/app_theme.dart';

class TravellerPlaceOptionsScreen extends StatefulWidget {
  final String title;
  final String categorySubtitle;
  final String imagePath;
  final int adultPrice;
  final int childPrice;
  final String duration;
  final String suitableFor;
  final String description;
  final String rating;

  const TravellerPlaceOptionsScreen({
    super.key,
    required this.title,
    required this.categorySubtitle,
    required this.imagePath,
    this.adultPrice = 499,
    this.childPrice = 299,
    this.duration = '2 – 3 hours',
    this.suitableFor = 'All Ages',
    this.description =
        'Explore one of Visakhapatnam\'s most iconic coastal experiences with curated local insights, scenic viewpoints, and flexible guided timing.',
    this.rating = '4.8 (2.1K)',
  });

  @override
  State<TravellerPlaceOptionsScreen> createState() =>
      _TravellerPlaceOptionsScreenState();
}

class _TravellerPlaceOptionsScreenState
    extends State<TravellerPlaceOptionsScreen> {
  // 0 = Details, 1 = Select Options (matches screenshot default)
  int _activeTab = 1;

  late List<DateTime> _quickDates;
  int _selectedDateIndex = 0;
  DateTime? _customPickedDate;

  final List<String> _timeslots = const [
    '09:00 AM',
    '11:00 AM',
    '01:00 PM',
    '04:00 PM',
  ];
  int _selectedTimeIndex = 1; // 11:00 AM default

  int _adults = 0;
  int _children = 0;
  int _infants = 0;
  static const int _maxGuests = 6;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _quickDates = List.generate(
      4,
      (i) => DateTime(now.year, now.month, now.day + i + 1),
    );
  }

  int get _totalGuests => _adults + _children + _infants;

  int get _totalPrice =>
      (_adults * widget.adultPrice) + (_children * widget.childPrice);

  DateTime get _selectedDate =>
      _customPickedDate ?? _quickDates[_selectedDateIndex];

  String _monthShort(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[month - 1];
  }

  String get _monthRangeLabel {
    final first = _quickDates.first;
    final last = _quickDates.last;
    if (first.month == last.month) {
      return '${_monthShort(first.month)} ${first.year}';
    }
    return '${_monthShort(first.month)} / ${_monthShort(last.month)} ${last.year}';
  }

  String _formatFullDate(DateTime d) {
    return '${d.day} ${_monthShort(d.month)} ${d.year}';
  }

  Future<void> _openAllDatesPicker() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (picked != null && mounted) {
      setState(() {
        _customPickedDate = picked;
        _selectedDateIndex = -1;
      });
    }
  }

  void _incrementGuest(String type) {
    if (_totalGuests >= _maxGuests) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Maximum $_maxGuests guests allowed per booking.',
            style: AppTheme.sans(color: Colors.white, fontSize: 12.5),
          ),
          backgroundColor: AppTheme.darkNavy,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    setState(() {
      if (type == 'adult') _adults++;
      if (type == 'child') _children++;
      if (type == 'infant') _infants++;
    });
  }

  void _decrementGuest(String type) {
    setState(() {
      if (type == 'adult' && _adults > 0) _adults--;
      if (type == 'child' && _children > 0) _children--;
      if (type == 'infant' && _infants > 0) _infants--;
    });
  }

  void _handleAddToCart() {
    if (_totalGuests == 0) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select at least 1 Adult or Child to add to cart.',
            style: AppTheme.sans(color: Colors.white, fontSize: 12.5),
          ),
          backgroundColor: AppTheme.primaryRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final item = TripCartItem(
      id: '${widget.title}_${DateTime.now().millisecondsSinceEpoch}',
      title: widget.title,
      subtitle: widget.categorySubtitle,
      imagePath: widget.imagePath,
      dateLabel: _formatFullDate(_selectedDate),
      timeslot: _timeslots[_selectedTimeIndex],
      adults: _adults,
      children: _children,
      infants: _infants,
      totalPrice: _totalPrice,
    );

    TripCartStore.instance.addItem(item);
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAEEE2),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. TOP APP BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
                    _activeTab == 0 ? 'Place Details' : 'Select Options',
                    style: AppTheme.serif(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                  ValueListenableBuilder<List<WishlistDestination>>(
                    valueListenable: WishlistStore.instance.itemsNotifier,
                    builder: (context, _, __) {
                      final isSaved =
                          WishlistStore.instance.contains(widget.title);
                      return GestureDetector(
                        onTap: () {
                          final added = WishlistStore.instance.toggle(
                            WishlistDestination(
                              title: widget.title,
                              subtitle: widget.categorySubtitle,
                              imagePath: widget.imagePath,
                              adultPrice: widget.adultPrice,
                              childPrice: widget.childPrice,
                              duration: widget.duration,
                              rating: widget.rating,
                            ),
                          );
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                added
                                    ? 'Saved ${widget.title} to Wishlist!'
                                    : 'Removed ${widget.title} from Wishlist',
                                style: AppTheme.sans(color: Colors.white),
                              ),
                              backgroundColor: AppTheme.darkNavy,
                              duration: const Duration(milliseconds: 1400),
                            ),
                          );
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBF7),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.softBorder),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFDC9566)
                                    .withValues(alpha: 0.12),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            isSaved
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isSaved
                                ? AppTheme.primaryRed
                                : AppTheme.primaryOrange,
                            size: 20,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // 2. DETAILS / SELECT OPTIONS TABS
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppTheme.softBorder, width: 1),
                ),
              ),
              child: Row(
                children: [
                  _buildTopTab(index: 0, label: 'Details'),
                  _buildTopTab(index: 1, label: 'Select Options'),
                ],
              ),
            ),

            // 3. TAB CONTENT
            Expanded(
              child: _activeTab == 0
                  ? _buildDetailsTab()
                  : _buildSelectOptionsTab(),
            ),
          ],
        ),
      ),

      // 4. BOTTOM TOTAL & ADD TO CART BAR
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
              blurRadius: 14,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFAD7BF)),
              ),
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                color: AppTheme.primaryOrange,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total',
                  style: AppTheme.sans(
                    fontSize: 11.5,
                    color: AppTheme.slateText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '₹$_totalPrice',
                  style: AppTheme.sans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryOrange,
                    height: 1.1,
                  ),
                ),
              ],
            ),
            const Spacer(),
            GestureDetector(
              onTap: _handleAddToCart,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 28),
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
                    const Icon(
                      Icons.shopping_cart_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Add to Cart',
                      style: AppTheme.sans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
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

  Widget _buildTopTab({required int index, required String label}) {
    final isSelected = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _activeTab = index),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                label,
                style: AppTheme.sans(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? AppTheme.primaryOrange
                      : AppTheme.slateText,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2.5,
              width: double.infinity,
              color: isSelected ? AppTheme.primaryOrange : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  // ==================== SELECT OPTIONS TAB ====================

  Widget _buildSelectOptionsTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. PLACE SUMMARY CARD
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF7),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.softBorder),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFDC9566).withValues(alpha: 0.10),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    widget.imagePath,
                    width: 112,
                    height: 88,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 112,
                      height: 88,
                      color: AppTheme.iconBoxBg,
                      child: const Icon(
                        Icons.landscape_rounded,
                        color: AppTheme.primaryOrange,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.serif(
                          fontSize: 16.5,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkNavy,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.categorySubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.sans(
                          fontSize: 11.5,
                          color: AppTheme.slateText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMiniMeta(
                              Icons.schedule_rounded,
                              'Duration',
                              widget.duration,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildMiniMeta(
                              Icons.people_outline_rounded,
                              'Suitable for',
                              widget.suitableFor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 2. SELECT DATE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.date_range_rounded,
                    color: AppTheme.primaryOrange,
                    size: 18,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Select Date',
                    style: AppTheme.sans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _openAllDatesPicker,
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      color: AppTheme.slateText,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _customPickedDate != null
                          ? _formatFullDate(_customPickedDate!)
                          : _monthRangeLabel,
                      style: AppTheme.sans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.slateText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < _quickDates.length; i++) ...[
                  Expanded(
                    child: _buildDateCard(
                      date: _quickDates[i],
                      selected: _selectedDateIndex == i && _customPickedDate == null,
                      onTap: () {
                        setState(() {
                          _selectedDateIndex = i;
                          _customPickedDate = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: GestureDetector(
                    onTap: _openAllDatesPicker,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 82),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      decoration: BoxDecoration(
                        color: _customPickedDate != null
                            ? const Color(0xFFFFF1E6)
                            : const Color(0xFFFFFBF7),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _customPickedDate != null
                              ? AppTheme.primaryOrange
                              : AppTheme.softBorder,
                          width: _customPickedDate != null ? 1.6 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _customPickedDate != null ? 'Picked' : 'All Dates',
                              maxLines: 1,
                              style: AppTheme.sans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: _customPickedDate != null
                                    ? AppTheme.primaryOrange
                                    : AppTheme.slateText,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Icon(
                            Icons.calendar_month_rounded,
                            size: 22,
                            color: _customPickedDate != null
                                ? AppTheme.primaryOrange
                                : AppTheme.darkNavy,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 3. SELECT TIMESLOT
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                color: AppTheme.primaryOrange,
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                'Select Timeslot',
                style: AppTheme.sans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: List.generate(_timeslots.length, (i) {
              final selected = _selectedTimeIndex == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedTimeIndex = i),
                  child: Container(
                    margin: EdgeInsets.only(right: i < _timeslots.length - 1 ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      gradient: selected ? AppTheme.primaryGradient : null,
                      color: selected ? null : const Color(0xFFFFFBF7),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? Colors.transparent
                            : AppTheme.softBorder,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppTheme.primaryOrange.withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        _timeslots[i],
                        style: AppTheme.sans(
                          fontSize: 11.5,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.w600,
                          color: selected ? Colors.white : AppTheme.darkNavy,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 20),

          // 4. SELECT QUANTITY
          Row(
            children: [
              const Icon(
                Icons.people_outline_rounded,
                color: AppTheme.primaryOrange,
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                'Select Quantity',
                style: AppTheme.sans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '(Max $_maxGuests per booking)',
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
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
            child: Column(
              children: [
                _buildQuantityRow(
                  label: 'Adult (12+)',
                  priceLabel: '₹${widget.adultPrice}',
                  count: _adults,
                  onMinus: () => _decrementGuest('adult'),
                  onPlus: () => _incrementGuest('adult'),
                ),
                const Divider(height: 1, color: Color(0xFFF3E4D6)),
                _buildQuantityRow(
                  label: 'Child (5–11)',
                  priceLabel: '₹${widget.childPrice}',
                  count: _children,
                  onMinus: () => _decrementGuest('child'),
                  onPlus: () => _incrementGuest('child'),
                ),
                const Divider(height: 1, color: Color(0xFFF3E4D6)),
                _buildQuantityRow(
                  label: 'Infant (0–4)',
                  priceLabel: 'Free',
                  count: _infants,
                  onMinus: () => _decrementGuest('infant'),
                  onPlus: () => _incrementGuest('infant'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMeta(IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFFFFECE0),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.primaryOrange, size: 13),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.sans(fontSize: 9.5, color: AppTheme.slateText),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.sans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateCard({
    required DateTime date,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 82),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF1E6) : const Color(0xFFFFFBF7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.primaryOrange : AppTheme.softBorder,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _monthShort(date.month),
              style: AppTheme.sans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? AppTheme.primaryOrange : AppTheme.slateText,
              ),
            ),
            Text(
              '${date.day}',
              style: AppTheme.serif(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.15,
                color: selected ? AppTheme.primaryOrange : AppTheme.darkNavy,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '₹${widget.adultPrice}',
                maxLines: 1,
                style: AppTheme.sans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppTheme.primaryOrange : AppTheme.slateText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityRow({
    required String label,
    required String priceLabel,
    required int count,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTheme.sans(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.darkNavy,
              ),
            ),
          ),
          Text(
            priceLabel,
            style: AppTheme.sans(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkNavy,
            ),
          ),
          const SizedBox(width: 16),
          _qtyBtn(Icons.remove_rounded, onMinus, enabled: count > 0),
          SizedBox(
            width: 30,
            child: Center(
              child: Text(
                '$count',
                style: AppTheme.sans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
            ),
          ),
          _qtyBtn(
            Icons.add_rounded,
            onPlus,
            enabled: _totalGuests < _maxGuests,
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap, {bool enabled = true}) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1E6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled
                ? const Color(0xFFFAD7BF)
                : AppTheme.softBorder.withValues(alpha: 0.6),
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppTheme.primaryOrange : AppTheme.slateText,
        ),
      ),
    );
  }

  // ==================== DETAILS TAB ====================

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                Image.asset(
                  widget.imagePath,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    color: AppTheme.iconBoxBg,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFF59E0B),
                          size: 15,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.rating,
                          style: AppTheme.sans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.title,
            style: AppTheme.serif(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkNavy,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1.5),
                child: Icon(
                  Icons.location_on_rounded,
                  color: AppTheme.primaryOrange,
                  size: 15,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  widget.categorySubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sans(
                    fontSize: 12.5,
                    color: AppTheme.slateText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.softBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About this Experience',
                  style: AppTheme.serif(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.description,
                  style: AppTheme.sans(
                    fontSize: 12.5,
                    height: 1.5,
                    color: const Color(0xFF4B5563),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.softBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Highlights & Inclusions',
                  style: AppTheme.serif(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavy,
                  ),
                ),
                const SizedBox(height: 8),
                _highlightRow('Verified local Travel Buddy guide & safety check-in'),
                _highlightRow('Flexible timeslots & instant mobile confirmation'),
                _highlightRow('Free cancellation up to 24 hours before start'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryOrange,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: () => setState(() => _activeTab = 1),
              child: Text(
                'Select Date & Options →',
                style: AppTheme.sans(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _highlightRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF16A34A),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTheme.sans(fontSize: 12.5, color: AppTheme.darkNavy),
            ),
          ),
        ],
      ),
    );
  }
}
