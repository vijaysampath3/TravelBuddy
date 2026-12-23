import 'package:flutter/material.dart';
import '../models/traveller_registration_data.dart';
import '../models/trip_cart_item.dart';
import '../models/wishlist_store.dart';
import '../theme/app_theme.dart';
import 'traveller_booking_step1_complete.dart';
import 'traveller_place_options_screen.dart';

class _TripExperience {
  final String title;
  final String category;
  final String city;
  final String description;
  final String imagePath;
  final int price;
  final String duration;
  final String suitableFor;
  final String rating;
  final bool isPopular;

  const _TripExperience({
    required this.title,
    required this.category,
    required this.city,
    required this.description,
    required this.imagePath,
    required this.price,
    required this.duration,
    required this.suitableFor,
    required this.rating,
    this.isPopular = false,
  });
}

class TravellerPlanTripResultsScreen extends StatefulWidget {
  final TravellerRegistrationData registrationData;
  final String destination;
  final String dateLabel;
  final String initialCategory;

  const TravellerPlanTripResultsScreen({
    super.key,
    required this.registrationData,
    required this.destination,
    required this.dateLabel,
    this.initialCategory = 'Anything',
  });

  @override
  State<TravellerPlanTripResultsScreen> createState() =>
      _TravellerPlanTripResultsScreenState();
}

class _TravellerPlanTripResultsScreenState
    extends State<TravellerPlanTripResultsScreen> {
  final List<String> _chipCategories = const [
    'All',
    'Beaches',
    'Temples',
    'Nature',
    'Museums',
    'Water Sports',
    'Day Trips',
  ];

  late String _selectedChip;
  String _sortBy = 'Recommended';

  final List<_TripExperience> _allExperiences = const [
    _TripExperience(
      title: 'RK Beach Experience',
      category: 'Beaches',
      city: 'Visakhapatnam',
      description:
          'Enjoy golden sands, scenic coastline and vibrant beach life.',
      imagePath: 'assets/images/booking_rk_beach.png',
      price: 499,
      duration: '2 – 3 hours',
      suitableFor: 'Family Friendly',
      rating: '4.7 (12.4K reviews)',
      isPopular: true,
    ),
    _TripExperience(
      title: 'Kailasagiri Hill & Ropeway',
      category: 'Nature',
      city: 'Visakhapatnam',
      description:
          'Panoramic city views, ropeway ride, park and giant Shiva statue.',
      imagePath: 'assets/images/booking_kailasagiri.png',
      price: 599,
      duration: '3 – 4 hours',
      suitableFor: 'All Ages',
      rating: '4.6 (8.9K reviews)',
    ),
    _TripExperience(
      title: 'INS Kursura Submarine Museum',
      category: 'Museums',
      city: 'Visakhapatnam',
      description:
          "Explore the real submarine and learn about India's maritime history.",
      imagePath: 'assets/images/booking_submarine.png',
      price: 399,
      duration: '1 – 2 hours',
      suitableFor: 'Family Friendly',
      rating: '4.5 (6.8K reviews)',
    ),
    _TripExperience(
      title: 'Simhachalam Temple',
      category: 'Temples',
      city: 'Visakhapatnam',
      description:
          'A sacred 11th-century temple with rich history and architecture.',
      imagePath: 'assets/images/booking_simhachalam.png',
      price: 299,
      duration: '2 – 3 hours',
      suitableFor: 'All Ages',
      rating: '4.8 (10.2K reviews)',
    ),
    _TripExperience(
      title: 'Rushikonda Water Sports',
      category: 'Water Sports',
      city: 'Visakhapatnam',
      description:
          'Surfing, jet skiing, kayaking and speed boating on Blue Flag sands.',
      imagePath: 'assets/images/booking_rushikonda.png',
      price: 799,
      duration: '2 – 3 hours',
      suitableFor: 'Adventure Lovers',
      rating: '4.8 (5.4K reviews)',
      isPopular: true,
    ),
    _TripExperience(
      title: 'Araku Valley Day Trip',
      category: 'Day Trips',
      city: 'Araku Valley',
      description:
          'Misty Eastern Ghats hills, coffee estates, waterfalls & Borra Caves.',
      imagePath: 'assets/images/booking_araku_hq.png',
      price: 1299,
      duration: 'Full Day',
      suitableFor: 'All Ages',
      rating: '4.9 (7.1K reviews)',
    ),
    _TripExperience(
      title: 'Yarada Beach Escape',
      category: 'Beaches',
      city: 'Visakhapatnam',
      description:
          'Secluded golden cove framed by lush green hills & calm waves.',
      imagePath: 'assets/images/booking_yarada.png',
      price: 699,
      duration: '3 hours',
      suitableFor: 'Couples & Families',
      rating: '4.8 (3.2K reviews)',
    ),
    _TripExperience(
      title: "Dolphin's Nose Viewpoint",
      category: 'Nature',
      city: 'Visakhapatnam',
      description:
          'Historic lighthouse perched on a dramatic coastal cliff above the bay.',
      imagePath: 'assets/images/booking_dolphins_nose.png',
      price: 250,
      duration: '1.5 – 2 hours',
      suitableFor: 'All Ages',
      rating: '4.6 (4.1K reviews)',
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory == 'Anything' ||
        !_chipCategories.contains(widget.initialCategory)) {
      _selectedChip = 'All';
    } else {
      _selectedChip = widget.initialCategory;
    }
  }

  List<_TripExperience> get _filteredExperiences {
    final list = _allExperiences.where((exp) {
      if (_selectedChip == 'All') return true;
      return exp.category == _selectedChip;
    }).toList();

    if (_sortBy == 'Price: Low to High') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortBy == 'Price: High to Low') {
      list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  void _quickAddToCart(_TripExperience exp) {
    final item = TripCartItem(
      id: '${exp.title}_${DateTime.now().millisecondsSinceEpoch}',
      title: exp.title,
      subtitle: '${exp.category} • ${exp.city}',
      imagePath: exp.imagePath,
      dateLabel: widget.dateLabel,
      timeslot: '11:00 AM',
      adults: 1,
      children: 0,
      infants: 0,
      totalPrice: exp.price,
    );
    TripCartStore.instance.addItem(item);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added ${exp.title} to Cart!',
          style: AppTheme.sans(color: Colors.white),
        ),
        backgroundColor: AppTheme.darkNavy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        duration: const Duration(seconds: 5),
        // Popups with an action stay open until tapped unless this is false.
        persist: false,
        action: SnackBarAction(
          label: 'Book Now',
          textColor: AppTheme.primaryOrange,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TravellerCompleteBookingScreen(
                  item: item,
                  registrationData: widget.registrationData,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openCartFromResults() {
    final items = TripCartStore.instance.items;
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your cart is empty. Tap Add to Cart on any experience!',
            style: AppTheme.sans(color: Colors.white),
          ),
          backgroundColor: AppTheme.darkNavy,
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TravellerCompleteBookingScreen(
          item: items.last,
          registrationData: widget.registrationData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredExperiences;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFFAEEE2),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. TOP HEADER BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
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
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppTheme.darkNavy,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBF7),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppTheme.softBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: AppTheme.primaryOrange,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              widget.destination,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.sans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.darkNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _openCartFromResults,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBF7),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.softBorder),
                      ),
                      child: ValueListenableBuilder<List<TripCartItem>>(
                        valueListenable: TripCartStore.instance.itemsNotifier,
                        builder: (_, items, __) => Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.shopping_cart_outlined,
                              color: AppTheme.primaryRed,
                              size: 19,
                            ),
                            if (items.isNotEmpty)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: AppTheme.primaryOrange,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${items.length}',
                                    style: AppTheme.sans(
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. CATEGORY FILTER CHIPS
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _chipCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final cat = _chipCategories[i];
                  final selected = _selectedChip == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedChip = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: selected ? AppTheme.primaryGradient : null,
                        color: selected ? null : const Color(0xFFFFFBF7),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? Colors.transparent
                              : AppTheme.softBorder,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: AppTheme.sans(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.w600,
                          color: selected ? Colors.white : AppTheme.darkNavy,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 3. COUNT & SORT BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${results.length} experiences',
                    style: AppTheme.sans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.slateText,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (v) => setState(() => _sortBy = v),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'Recommended',
                        child: Text('Recommended'),
                      ),
                      PopupMenuItem(
                        value: 'Price: Low to High',
                        child: Text('Price: Low to High'),
                      ),
                      PopupMenuItem(
                        value: 'Price: High to Low',
                        child: Text('Price: High to Low'),
                      ),
                    ],
                    child: Row(
                      children: [
                        Text(
                          'Sort by  ',
                          style: AppTheme.sans(
                            fontSize: 12,
                            color: AppTheme.slateText,
                          ),
                        ),
                        const Icon(
                          Icons.swap_vert_rounded,
                          size: 16,
                          color: AppTheme.darkNavy,
                        ),
                        Text(
                          ' $_sortBy',
                          style: AppTheme.sans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: AppTheme.darkNavy,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 4. EXPERIENCE LIST
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPad + 24),
                itemCount: results.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (_, index) => _buildExperienceCard(results[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExperienceCard(_TripExperience exp) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TravellerPlaceOptionsScreen(
              title: exp.title,
              categorySubtitle: '${exp.category} • ${exp.city}',
              imagePath: exp.imagePath,
              adultPrice: exp.price,
              childPrice: (exp.price * 0.6).round(),
              duration: exp.duration,
              suitableFor: exp.suitableFor,
              description: exp.description,
              rating: exp.rating,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.softBorder),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFDC9566).withValues(alpha: 0.10),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image + Badge + Wishlist
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(19)),
                  child: Image.asset(
                    exp.imagePath,
                    height: 132,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 132,
                      color: AppTheme.iconBoxBg,
                    ),
                  ),
                ),
                if (exp.isPopular)
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBF7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: AppTheme.primaryOrange,
                            size: 13,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Most Popular',
                            style: AppTheme.sans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: ValueListenableBuilder<List<WishlistDestination>>(
                    valueListenable: WishlistStore.instance.itemsNotifier,
                    builder: (_, __, ___) {
                      final saved = WishlistStore.instance.contains(exp.title);
                      return GestureDetector(
                        onTap: () {
                          final added = WishlistStore.instance.toggle(
                            WishlistDestination(
                              title: exp.title,
                              subtitle: '${exp.category} • ${exp.city}',
                              imagePath: exp.imagePath,
                              adultPrice: exp.price,
                              childPrice: (exp.price * 0.6).round(),
                              duration: exp.duration,
                              rating: exp.rating,
                            ),
                          );
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                added
                                    ? 'Saved ${exp.title} to Wishlist!'
                                    : 'Removed from Wishlist',
                                style: AppTheme.sans(color: Colors.white),
                              ),
                              backgroundColor: AppTheme.darkNavy,
                              duration: const Duration(milliseconds: 1100),
                            ),
                          );
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            saved
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 17,
                            color: saved
                                ? AppTheme.primaryRed
                                : AppTheme.primaryOrange,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${exp.category} • ${exp.city}',
                          style: AppTheme.sans(
                            fontSize: 10.5,
                            color: AppTheme.slateText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          exp.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.serif(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          exp.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.sans(
                            fontSize: 11,
                            color: AppTheme.slateText,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.schedule_rounded,
                                    size: 13, color: AppTheme.primaryOrange),
                                const SizedBox(width: 3),
                                Text(
                                  exp.duration,
                                  style: AppTheme.sans(
                                    fontSize: 10.5,
                                    color: AppTheme.slateText,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.people_outline_rounded,
                                    size: 13, color: AppTheme.primaryOrange),
                                const SizedBox(width: 3),
                                Text(
                                  exp.suitableFor,
                                  style: AppTheme.sans(
                                    fontSize: 10.5,
                                    color: AppTheme.slateText,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                size: 14, color: Color(0xFFF59E0B)),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                exp.rating,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.sans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${exp.price}',
                        style: AppTheme.sans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryOrange,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        'per person',
                        style: AppTheme.sans(
                          fontSize: 10,
                          color: AppTheme.slateText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => _quickAddToCart(exp),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryRed
                                    .withValues(alpha: 0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.shopping_cart_outlined,
                                color: Colors.white,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Add to Cart',
                                style: AppTheme.sans(
                                  fontSize: 11,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
