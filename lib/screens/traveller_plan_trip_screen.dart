import 'package:flutter/material.dart';
import '../models/traveller_registration_data.dart';
import '../theme/app_theme.dart';
import 'traveller_plan_trip_results_screen.dart';

class TravellerPlanTripScreen extends StatefulWidget {
  final TravellerRegistrationData data;
  final int initialDays;

  const TravellerPlanTripScreen({
    super.key,
    required this.data,
    this.initialDays = 3,
  });

  @override
  State<TravellerPlanTripScreen> createState() =>
      _TravellerPlanTripScreenState();
}

class _TravellerPlanTripScreenState extends State<TravellerPlanTripScreen> {
  String _destination = 'Visakhapatnam';
  late DateTime _startDate;
  late DateTime _endDate;
  String _selectedCategory = 'Anything';

  final List<String> _destinations = const [
    'Visakhapatnam',
    'Araku Valley',
    'Rushikonda Beach',
    'Bheemili Beach',
    'Simhachalam',
    'Vizag + Araku',
  ];

  final List<_CategoryOption> _categories = const [
    _CategoryOption('Anything', Icons.confirmation_number_outlined, Color(0xFFFF5E36)),
    _CategoryOption('Beaches', Icons.beach_access_rounded, Color(0xFF0284C7)),
    _CategoryOption('Adventure', Icons.hiking_rounded, Color(0xFFEA580C)),
    _CategoryOption('Temples', Icons.temple_hindu_rounded, Color(0xFFD97706)),
    _CategoryOption('Nature', Icons.eco_rounded, Color(0xFF16A34A)),
    _CategoryOption('Museums', Icons.museum_rounded, Color(0xFFB45309)),
    _CategoryOption('Food', Icons.restaurant_rounded, Color(0xFFE11D48)),
    _CategoryOption('Family', Icons.family_restroom_rounded, Color(0xFF9333EA)),
    _CategoryOption('Water Sports', Icons.surfing_rounded, Color(0xFF0891B2)),
    _CategoryOption('Day Trips', Icons.directions_bus_rounded, Color(0xFF2563EB)),
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day + 1);
    _endDate = _startDate.add(Duration(days: widget.initialDays.clamp(1, 14)));
  }

  String _monthShort(int m) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[m - 1];
  }

  String _monthLong(int m) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return months[m - 1];
  }

  String _formatRange(DateTime start, DateTime end) {
    return '${_monthShort(start.month)} ${start.day} - ${_monthShort(end.month)} ${end.day}';
  }

  String _formatFull(DateTime d) {
    return '${_monthShort(d.month)} ${d.day}, ${d.year}';
  }

  // ==================== DESTINATION PICKER ====================

  void _openDestinationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.72,
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: const BoxDecoration(
          color: Color(0xFFFFFBF7),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.softBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Select Destination',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.serif(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkNavy,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppTheme.inputBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.softBorder),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppTheme.darkNavy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _destinations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final city = _destinations[i];
                    final isSelected = _destination == city;
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          setState(() => _destination = city);
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFFFF1E6)
                                : AppTheme.inputBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryOrange
                                  : AppTheme.softBorder,
                              width: isSelected ? 1.4 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 20,
                                color: isSelected
                                    ? AppTheme.primaryOrange
                                    : AppTheme.slateText,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  city,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.sans(
                                    fontSize: 14,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppTheme.primaryOrange
                                        : AppTheme.darkNavy,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppTheme.primaryOrange,
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== SELECT DATES SHEET (Screen 2) ====================

  void _openSelectDatesSheet() {
    DateTime tempStart = _startDate;
    DateTime tempEnd = _endDate;
    DateTime baseMonth = DateTime(tempStart.year, tempStart.month, 1);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          void selectDay(DateTime day) {
            setSheetState(() {
              if (day.isBefore(tempStart) || !tempStart.isAtSameMomentAs(tempEnd)) {
                tempStart = day;
                tempEnd = day;
              } else {
                tempEnd = day;
              }
            });
          }

          final nextMonth = DateTime(baseMonth.year, baseMonth.month + 1, 1);

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.86,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            decoration: const BoxDecoration(
              color: Color(0xFFFFFBF7),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.softBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Dates',
                        style: AppTheme.serif(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkNavy,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppTheme.inputBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.softBorder),
                          ),
                          child: const Icon(Icons.close_rounded,
                              size: 18, color: AppTheme.darkNavy),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Start / End date summary boxes
                  Row(
                    children: [
                      Expanded(
                        child: _dateSummaryBox(
                          'Start Date',
                          _formatFull(tempStart),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _dateSummaryBox(
                          'End Date',
                          _formatFull(tempEnd),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Quick presets
                  Row(
                    children: [
                      _presetChip('Today', () {
                        final n = DateTime.now();
                        setSheetState(() {
                          tempStart = DateTime(n.year, n.month, n.day);
                          tempEnd = tempStart;
                          baseMonth = DateTime(n.year, n.month, 1);
                        });
                      }),
                      const SizedBox(width: 8),
                      _presetChip('This Weekend', () {
                        final n = DateTime.now();
                        final daysToSat = (6 - n.weekday) % 7;
                        final sat = DateTime(n.year, n.month, n.day + daysToSat);
                        setSheetState(() {
                          tempStart = sat;
                          tempEnd = sat.add(const Duration(days: 1));
                          baseMonth = DateTime(sat.year, sat.month, 1);
                        });
                      }),
                      const SizedBox(width: 8),
                      _presetChip('Next Week', () {
                        final n = DateTime.now().add(const Duration(days: 7));
                        setSheetState(() {
                          tempStart = DateTime(n.year, n.month, n.day);
                          tempEnd = tempStart.add(const Duration(days: 4));
                          baseMonth = DateTime(n.year, n.month, 1);
                        });
                      }),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Scrollable calendars (2 months)
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          _buildMonthCalendar(
                            month: baseMonth,
                            start: tempStart,
                            end: tempEnd,
                            onSelect: selectDay,
                            showArrows: true,
                            onPrev: () => setSheetState(() {
                              baseMonth =
                                  DateTime(baseMonth.year, baseMonth.month - 1, 1);
                            }),
                            onNext: () => setSheetState(() {
                              baseMonth =
                                  DateTime(baseMonth.year, baseMonth.month + 1, 1);
                            }),
                          ),
                          const SizedBox(height: 18),
                          _buildMonthCalendar(
                            month: nextMonth,
                            start: tempStart,
                            end: tempEnd,
                            onSelect: selectDay,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Apply Dates Button
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _startDate = tempStart;
                        _endDate = tempEnd;
                      });
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: double.infinity,
                      height: 48,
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
                      child: Center(
                        child: Text(
                          'Apply Dates (${_formatRange(tempStart, tempEnd)})',
                          style: AppTheme.sans(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dateSummaryBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.softBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.sans(fontSize: 10.5, color: AppTheme.slateText),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 14, color: AppTheme.darkNavy),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavy,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _presetChip(String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5EE),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFAD7BF)),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: AppTheme.sans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryRed,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMonthCalendar({
    required DateTime month,
    required DateTime start,
    required DateTime end,
    required ValueChanged<DateTime> onSelect,
    bool showArrows = false,
    VoidCallback? onPrev,
    VoidCallback? onNext,
  }) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstWeekdayOffset = month.weekday % 7; // Sun = 0
    final totalCells = firstWeekdayOffset + daysInMonth;
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_monthLong(month.month)} ${month.year}',
              style: AppTheme.serif(
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkNavy,
              ),
            ),
            if (showArrows)
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded,
                        color: AppTheme.darkNavy),
                    onPressed: onPrev,
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded,
                        color: AppTheme.darkNavy),
                    onPressed: onNext,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: weekdays
              .map(
                (d) => Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: AppTheme.sans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.slateText,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.05,
          ),
          itemCount: totalCells,
          itemBuilder: (_, index) {
            if (index < firstWeekdayOffset) return const SizedBox.shrink();
            final dayNum = index - firstWeekdayOffset + 1;
            final day = DateTime(month.year, month.month, dayNum);
            final isStart = day.year == start.year &&
                day.month == start.month &&
                day.day == start.day;
            final isEnd = day.year == end.year &&
                day.month == end.month &&
                day.day == end.day;
            final inRange = day.isAfter(start) && day.isBefore(end);

            return GestureDetector(
              onTap: () => onSelect(day),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: inRange
                      ? const Color(0xFFFFE4D3)
                      : Colors.transparent,
                ),
                child: Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: (isStart || isEnd)
                          ? AppTheme.primaryOrange
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$dayNum',
                      style: AppTheme.sans(
                        fontSize: 12.5,
                        fontWeight: (isStart || isEnd || inRange)
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: (isStart || isEnd)
                            ? Colors.white
                            : AppTheme.darkNavy,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ==================== SELECT CATEGORY SHEET (Screen 3) ====================

  void _openSelectCategorySheet() {
    String tempCat = _selectedCategory;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          height: MediaQuery.of(ctx).size.height * 0.80,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          decoration: const BoxDecoration(
            color: Color(0xFFFFFBF7),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.softBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Category',
                      style: AppTheme.serif(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkNavy,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppTheme.inputBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.softBorder),
                        ),
                        child: const Icon(Icons.close_rounded,
                            size: 18, color: AppTheme.darkNavy),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.55,
                    ),
                    itemCount: _categories.length,
                    itemBuilder: (_, i) {
                      final cat = _categories[i];
                      final selected = tempCat == cat.name;
                      return GestureDetector(
                        onTap: () => setSheetState(() => tempCat = cat.name),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFFFF5EE)
                                : AppTheme.inputBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected
                                  ? AppTheme.primaryOrange
                                  : AppTheme.softBorder,
                              width: selected ? 1.6 : 1,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: cat.color.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(cat.icon,
                                        color: cat.color, size: 22),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    cat.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.serif(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: selected
                                          ? AppTheme.primaryRed
                                          : AppTheme.darkNavy,
                                    ),
                                  ),
                                ],
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppTheme.primaryOrange
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? AppTheme.primaryOrange
                                          : AppTheme.slateText
                                              .withValues(alpha: 0.45),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: selected
                                      ? const Icon(Icons.check_rounded,
                                          size: 13, color: Colors.white)
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategory = tempCat);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    width: double.infinity,
                    height: 48,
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
                    child: Center(
                      child: Text(
                        'Apply Category',
                        style: AppTheme.sans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== BUILD (Screen 1) ====================

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFFAEEE2),
      body: Column(
        children: [
          // 1. SCENIC HEADER BANNER
          SizedBox(
            height: 270 + topPad * 0.5,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/duration_header_clean.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.warmHeaderGradient,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFFF8F0).withValues(alpha: 0.85),
                        const Color(0xFFFFF8F0).withValues(alpha: 0.30),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 0.85],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Positioned(
                  top: topPad + 10,
                  left: 16,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBF7),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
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
                ),
                Positioned(
                  top: topPad + 64,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Plan Your ',
                              style: AppTheme.serif(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkNavy,
                              ),
                            ),
                            TextSpan(
                              text: 'Trip',
                              style: AppTheme.serif(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Explore tours, beaches, temples and more',
                        style: AppTheme.sans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF4B433B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. ROUNDED FORM SHEET
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFFAEEE2),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20, 22, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What are you looking for?',
                        style: AppTheme.serif(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkNavy,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Destination Card
                      _buildSelectorCard(
                        icon: Icons.location_on_rounded,
                        label: 'Destination *',
                        value: _destination,
                        onTap: _openDestinationSheet,
                      ),
                      const SizedBox(height: 12),

                      // Date Card
                      _buildSelectorCard(
                        icon: Icons.calendar_today_rounded,
                        label: 'Date',
                        value: _formatRange(_startDate, _endDate),
                        onTap: _openSelectDatesSheet,
                      ),
                      const SizedBox(height: 12),

                      // Category Card
                      _buildSelectorCard(
                        icon: Icons.confirmation_number_outlined,
                        label: 'Category',
                        value: _selectedCategory,
                        onTap: _openSelectCategorySheet,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: const Color(0xFFFAEEE2),
        padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPad + 14),
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TravellerPlanTripResultsScreen(
                  registrationData: widget.data,
                  destination: _destination,
                  dateLabel: _formatRange(_startDate, _endDate),
                  initialCategory: _selectedCategory,
                ),
              ),
            );
          },
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryRed.withValues(alpha: 0.30),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Explore',
                  style: AppTheme.sans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorCard({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E6),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFAD7BF)),
              ),
              child: Icon(icon, color: AppTheme.primaryOrange, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTheme.sans(
                      fontSize: 11.5,
                      color: AppTheme.slateText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.sans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.slateText,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryOption {
  final String name;
  final IconData icon;
  final Color color;

  const _CategoryOption(this.name, this.icon, this.color);
}
