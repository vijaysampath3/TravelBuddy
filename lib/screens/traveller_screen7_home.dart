import 'package:flutter/material.dart';
import '../models/home_content.dart';
import '../models/map_content.dart';
import '../models/traveller_registration_data.dart';
import '../models/trip_cart_item.dart';
import '../models/wishlist_store.dart';
import '../services/remote_content.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_image.dart';
import '../widgets/category_icons.dart';
import '../widgets/reels_icon.dart';
import 'traveller_ai_assistant.dart';
import 'traveller_booking_step1_complete.dart';
import 'traveller_explore_map_screen.dart';
import 'traveller_place_options_screen.dart';
import 'traveller_plan_trip_screen.dart';
import 'traveller_reels_view.dart';
import 'traveller_screen_profile.dart';
import 'traveller_screen_sos.dart';
import 'traveller_screen_wishlist.dart';

class TravellerHomeScreen extends StatefulWidget {
  final TravellerRegistrationData data;
  const TravellerHomeScreen({super.key, required this.data});

  @override
  State<TravellerHomeScreen> createState() => _TravellerHomeScreenState();
}

class _TravellerHomeScreenState extends State<TravellerHomeScreen>
    with WidgetsBindingObserver {
  HomeItem? _selectedCategory; // Nothing is selected until it is tapped.
  // Open straight into Reels (index 3) when Traveller page loads
  int _selectedNavIndex = 3;
  late TextEditingController _searchCtrl;
  PageController? _bannerController;
  PageController get _featuredBannerController =>
      _bannerController ??= PageController();
  int _currentBannerPage = 0;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: '');
    _bannerController = PageController();
    WidgetsBinding.instance.addObserver(this);
    RemoteContent.home.content.addListener(_onContentChanged);
    RemoteContent.home.refresh();
    // Ready for when the map or a category that opens a map tag is tapped.
    RemoteContent.map.refresh();
    _hydrateFromSupabase();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      RemoteContent.home.refresh();
      RemoteContent.map.refresh();
      RemoteContent.reels.refresh();
    }
  }

  void _onContentChanged() {
    // The banners may be different ones now, so start from the first.
    setState(() => _currentBannerPage = 0);
    if (_featuredBannerController.hasClients) {
      _featuredBannerController.jumpToPage(0);
    }
  }

  Future<void> _hydrateFromSupabase() async {
    if (!SupabaseService.instance.isConfigured) return;
    final loaded = await SupabaseService.instance.loadTravellerDataInto(
      widget.data,
      emailHint: widget.data.email,
    );
    if (loaded && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    RemoteContent.home.content.removeListener(_onContentChanged);
    _searchCtrl.dispose();
    _bannerController?.dispose();
    super.dispose();
  }

  Future<void> _showAiAssistantDialog() async {
    final result = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => TravellerAiAssistantScreen(data: widget.data),
      ),
    );
    if (result != null && mounted) {
      _onBottomNavTapped(result);
    }
  }

  void _showCartSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFFBF7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ValueListenableBuilder<List<TripCartItem>>(
        valueListenable: TripCartStore.instance.itemsNotifier,
        builder: (ctx, cartItems, _) {
          final total = TripCartStore.instance.totalAmount;
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.softBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Trip Bookings Cart',
                        style: AppTheme.sectionHeading(),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (cartItems.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.inputBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.softBorder),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.shopping_cart_outlined,
                            color: AppTheme.primaryOrange,
                            size: 38,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Your Trip Cart is Empty',
                            style: AppTheme.cardTitle(fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap any destination on the home screen to select a date, timeslot & add it to your cart.',
                            textAlign: TextAlign.center,
                            style: AppTheme.body(fontSize: 12, color: AppTheme.slateText),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(ctx).size.height * 0.42,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: cartItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final item = cartItems[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.pop(ctx);
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => TravellerCompleteBookingScreen(
                                    item: item,
                                    registrationData: widget.data,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.inputBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.softBorder),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: AppImage(
                                    item.imagePath,
                                    width: 58,
                                    height: 58,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.destinationName(color: AppTheme.darkNavy),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.dateLabel} • ${item.timeslot}',
                                        style: AppTheme.body(
                                          fontSize: 11.5,
                                          color: AppTheme.slateText,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.guestSummary} • ₹${item.totalPrice}',
                                        style: AppTheme.price(color: AppTheme.primaryOrange),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppTheme.primaryRed,
                                    size: 20,
                                  ),
                                  onPressed: () =>
                                      TripCartStore.instance.removeItem(item.id),
                                ),
                              ],
                            ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryOrange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: () {
                          final firstItem = cartItems.first;
                          Navigator.pop(ctx);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TravellerCompleteBookingScreen(
                                item: firstItem,
                                registrationData: widget.data,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Proceed to Booking (${cartItems.length} Item${cartItems.length > 1 ? 's' : ''} • ₹$total)',
                          style: AppTheme.button(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openPlaceOptions({
    required String title,
    required String categorySubtitle,
    required String imagePath,
    int adultPrice = 499,
    int childPrice = 299,
    String duration = '2 – 3 hours',
    String rating = '4.8 (2.1K)',
  }) async {
    final added = await Navigator.of(context).push<TripCartItem>(
      MaterialPageRoute(
        builder: (_) => TravellerPlaceOptionsScreen(
          title: title,
          categorySubtitle: categorySubtitle,
          imagePath: imagePath,
          adultPrice: adultPrice,
          childPrice: childPrice,
          duration: duration,
          rating: rating,
        ),
      ),
    );

    if (added != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Added ${added.title} (${added.dateLabel}) to Cart!',
            style: AppTheme.body(color: Colors.white),
          ),
          backgroundColor: AppTheme.darkNavy,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          duration: const Duration(seconds: 5),
          // Popups with an action stay open until tapped unless this is false.
          persist: false,
          action: SnackBarAction(
            label: 'View Cart',
            textColor: AppTheme.primaryOrange,
            onPressed: _showCartSheet,
          ),
        ),
      );
    }
  }

  /// Opens the booking page, or the map for an item without a price.
  Future<void> _openItem(HomeItem item) async {
    final price = item.adultPrice;
    if (price == null) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TravellerExploreMapScreen()),
      );
      return;
    }
    await _openPlaceOptions(
      title: item.name,
      categorySubtitle: item.details,
      imagePath: item.image,
      adultPrice: price,
      childPrice: item.childPrice ?? price,
      duration: item.duration,
      rating: item.rating,
    );
  }

  void _toggleWishlistItem(HomeItem item) {
    final price = item.adultPrice ?? 0;
    _toggleWishlistPlace(
      title: item.name,
      subtitle: item.details,
      imagePath: item.image,
      adultPrice: price,
      childPrice: item.childPrice ?? price,
      duration: item.duration,
      rating: item.rating,
    );
  }

  void _toggleWishlistPlace({
    required String title,
    required String subtitle,
    required String imagePath,
    int adultPrice = 499,
    int childPrice = 299,
    String duration = '2 – 3 hours',
    String rating = '4.8 (2.1K)',
  }) {
    final added = WishlistStore.instance.toggle(
      WishlistDestination(
        title: title,
        subtitle: subtitle,
        imagePath: imagePath,
        adultPrice: adultPrice,
        childPrice: childPrice,
        duration: duration,
        rating: rating,
      ),
    );
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added ? 'Added $title to Wishlist!' : 'Removed $title from Wishlist',
          style: AppTheme.body(color: Colors.white),
        ),
        backgroundColor: AppTheme.darkNavy,
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }

  void _onBottomNavTapped(int index) {
    if (index == 0) RemoteContent.home.refresh();
    setState(() => _selectedNavIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final content = RemoteContent.home.content.value;
    final categories = content.items('category');
    final banners = content.items('hero_banner');
    final experiences = content.items('featured_experience');
    final trending = content.items('destination');
    final recommendations = content.items('recommendation');
    final planBanner = content.items('plan_trip_banner').firstOrNull;
    final isWishlist = _selectedNavIndex == 1;
    final isReels = _selectedNavIndex == 3;
    final isSos = _selectedNavIndex == 2;
    final isProfile = _selectedNavIndex == 4;
    return Scaffold(
      extendBody: true,
      backgroundColor: isReels ? const Color(0xFF0C0A09) : const Color(0xFFFAEEE2),
      body: isReels
          ? TravellerReelsView(
              onBackToHome: () => setState(() => _selectedNavIndex = 0),
            )
          : isWishlist
              ? TravellerWishlistScreen(
                  onBackToHome: () => setState(() => _selectedNavIndex = 0),
                )
          : isSos
              ? TravellerSosScreen(
                  data: widget.data,
                  onBackToHome: () => setState(() => _selectedNavIndex = 0),
                )
              : isProfile
                  ? TravellerProfileScreen(
                      data: widget.data,
                      onBackToHome: () => setState(() => _selectedNavIndex = 0),
                      onGoToReels: () => setState(() => _selectedNavIndex = 3),
                    )
                  : SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppTheme.primaryOrange,
          onRefresh: () => Future.wait([
            RemoteContent.home.refresh(force: true),
            RemoteContent.map.refresh(force: true),
          ]),
          child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.only(bottom: 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP SEARCH & ACTION BAR
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    // Search bar
                    Expanded(
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.inputBg,
                          borderRadius: BorderRadius.circular(24),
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
                            const Icon(Icons.search_rounded, color: AppTheme.primaryOrange, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                style: AppTheme.body(color: AppTheme.darkNavy),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  hintText: 'Search destinations...',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // "Ask AI" pill button
                    GestureDetector(
                      onTap: _showAiAssistantDialog,
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryRed.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 15),
                            const SizedBox(width: 5),
                            Text(
                              'Ask AI',
                              style: AppTheme.button(fontSize: 12.5, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Shopping Cart button
                    GestureDetector(
                      onTap: _showCartSheet,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFEDE6DD)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ValueListenableBuilder<List<TripCartItem>>(
                          valueListenable: TripCartStore.instance.itemsNotifier,
                          builder: (_, cartItems, __) => Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(Icons.shopping_cart_outlined, color: Color(0xFF2563EB), size: 20),
                              if (cartItems.isNotEmpty)
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Container(
                                    padding: const EdgeInsets.all(3.5),
                                    decoration: const BoxDecoration(
                                      color: AppTheme.primaryOrange,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${cartItems.length}',
                                      style: AppTheme.label(fontSize: 9, color: Colors.white),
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

              // 2. CATEGORY NAVIGATION ROW
              if (categories.isNotEmpty) ...[
                _buildCategoryRow(categories),
                const SizedBox(height: 12),
              ],

              if (banners.isNotEmpty) ...[
                // 3. FEATURED DESTINATION BANNER CAROUSEL
                SizedBox(
                  height: 224,
                  child: PageView.builder(
                    controller: _featuredBannerController,
                    itemCount: banners.length,
                    onPageChanged: (index) {
                      setState(() => _currentBannerPage = index);
                    },
                    itemBuilder: (context, index) {
                      final item = banners[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFFEDD5B8), width: 1.2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFDC9566).withValues(alpha: 0.16),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(23),
                            child: Stack(
                              children: [
                                // Background Destination photo
                                Positioned.fill(
                                  child: AppImage(
                                    item.image,
                                  ),
                                ),

                                // Warm sunset orange-cream gradient overlay on left
                                Positioned.fill(
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        stops: [0.0, 0.44, 0.72, 1.0],
                                        colors: [
                                          Color(0xFFFFF0E4), // Rich warm peach-orange
                                          Color(0xF2FFF0E4), // 95% opacity warm tone
                                          Color(0x66FFF0E4), // Gentle warm transition
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                // Warm bottom-left amber glow
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomLeft,
                                        end: Alignment.topRight,
                                        stops: const [0.0, 0.5, 1.0],
                                        colors: [
                                          const Color(0xFFFFD1B2).withValues(alpha: 0.45),
                                          const Color(0xFFFFD1B2).withValues(alpha: 0.12),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                // Wishlist Heart on Featured Banner
                                if (item.isBookable)
                                  Positioned(
                                    top: 12,
                                    right: 12,
                                    child: ValueListenableBuilder<List<WishlistDestination>>(
                                      valueListenable: WishlistStore.instance.itemsNotifier,
                                      builder: (_, __, ___) {
                                        final saved = WishlistStore.instance.contains(item.name);
                                        return GestureDetector(
                                          onTap: () => _toggleWishlistItem(item),
                                          child: Container(
                                            width: 34,
                                            height: 34,
                                            decoration: BoxDecoration(
                                              color: Colors.white.withValues(alpha: 0.90),
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.14),
                                                  blurRadius: 6,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Icon(
                                              saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                              color: saved ? AppTheme.primaryRed : AppTheme.darkNavy,
                                              size: 18,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),

                                // Slogan script on the right side
                                if (item.slogan.isNotEmpty)
                                  Positioned(
                                    bottom: 16,
                                    right: 16,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.42),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                                      ),
                                      child: Text(
                                        item.slogan,
                                        maxLines: 2,
                                        textAlign: TextAlign.right,
                                        style: AppTheme.destinationName(
                                          fontSize: 12,
                                          color: Colors.white,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  ),

                                // Content on the left
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Orange Category tag
                                          if (item.badge.isNotEmpty)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFECE0),
                                                borderRadius: BorderRadius.circular(7),
                                                border: Border.all(color: const Color(0xFFFFCCA8), width: 1),
                                              ),
                                              child: Text(
                                                item.badge,
                                                style: AppTheme.label(
                                                  fontSize: 9,
                                                  color: AppTheme.primaryOrange,
                                                  letterSpacing: 0.6,
                                                ),
                                              ),
                                            ),
                                          const SizedBox(height: 6),

                                          // Destination Name
                                          Text(
                                            item.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.destinationTitle(
                                              fontSize: 23,
                                              color: AppTheme.darkNavy,
                                              height: 1.15,
                                            ),
                                          ),
                                          const SizedBox(height: 4),

                                          // Subtitle
                                          Text(
                                            item.subtitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.body(
                                              fontSize: 11,
                                              color: const Color(0xFF6E5D52),
                                            ),
                                          ),
                                          const SizedBox(height: 6),

                                          // Info chips (Distance & Rating)
                                          Row(
                                            children: [
                                              if (item.distance.isNotEmpty) ...[
                                                const Icon(Icons.location_on_rounded, size: 13, color: AppTheme.primaryOrange),
                                                const SizedBox(width: 3),
                                                Text(item.distance, style: AppTheme.label(color: const Color(0xFF6E5D52))),
                                                const SizedBox(width: 10),
                                              ],
                                              if (item.rating.isNotEmpty) ...[
                                                const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                                                const SizedBox(width: 3),
                                                Text(
                                                  item.rating,
                                                  style: AppTheme.label(color: AppTheme.darkNavy),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),

                                      // Explore Now button
                                      GestureDetector(
                                        onTap: () => _openItem(item),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                            gradient: AppTheme.primaryGradient,
                                            borderRadius: BorderRadius.circular(20),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppTheme.primaryRed.withValues(alpha: 0.3),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'Explore Now',
                                                style: AppTheme.button(
                                                  fontSize: 12,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Icon(Icons.arrow_forward_rounded, size: 13, color: Colors.white),
                                            ],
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
                      );
                    },
                  ),
                ),

                // Interactive pagination dots for featured banner
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(banners.length, (i) {
                    final isActive = _currentBannerPage == i;
                    return GestureDetector(
                      onTap: () {
                        _featuredBannerController.animateToPage(
                          i,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: isActive ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isActive ? AppTheme.primaryOrange : const Color(0xFFECCBBA),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
              ],

              if (experiences.isNotEmpty) ...[
                // 4. FEATURED EXPERIENCES SECTION
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          content.title('featured_experience'),
                          style: AppTheme.sectionHeading(color: AppTheme.darkNavy),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Viewing all experiences', style: AppTheme.body(color: Colors.white))),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'See all',
                              style: AppTheme.button(fontSize: 12, color: AppTheme.primaryOrange),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.arrow_forward_rounded, size: 12, color: AppTheme.primaryOrange),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                _buildCardRow(
                  items: experiences,
                  perRow: 2,
                  gap: 12,
                  builder: _buildExperienceCard,
                ),
                const SizedBox(height: 20),
              ],

              if (trending.isNotEmpty) ...[
                // 5. TRENDING DESTINATIONS SECTION
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          content.title('destination'),
                          style: AppTheme.sectionHeading(color: AppTheme.darkNavy),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Viewing trending destinations', style: AppTheme.body(color: Colors.white))),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'See all',
                              style: AppTheme.button(fontSize: 12, color: AppTheme.primaryOrange),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.arrow_forward_rounded, size: 12, color: AppTheme.primaryOrange),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                _buildCardRow(
                  items: trending,
                  perRow: 4,
                  gap: 8,
                  builder: _buildCompactDestinationCard,
                ),
                const SizedBox(height: 20),
              ],

              if (recommendations.isNotEmpty) ...[
                // 6. AI RECOMMENDATIONS SECTION
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Row(
                        children: [
                          const Icon(Icons.auto_awesome_rounded, color: AppTheme.primaryOrange, size: 16),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              content.title('recommendation'),
                              style: AppTheme.sectionHeading(color: AppTheme.darkNavy),
                            ),
                          ),
                        ],
                      )),
                      GestureDetector(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Viewing all AI suggestions', style: AppTheme.body(color: Colors.white))),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'See all',
                              style: AppTheme.button(fontSize: 12, color: AppTheme.primaryOrange),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.arrow_forward_rounded, size: 12, color: AppTheme.primaryOrange),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                for (final item in recommendations) _buildRecommendationCard(item),
                const SizedBox(height: 10),
              ],

              if (planBanner != null) ...[
                // 7. PLAN MY TRIP SECTION
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Row(
                        children: [
                          const Icon(Icons.route_rounded, color: AppTheme.primaryOrange, size: 18),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              content.title('plan_trip_banner'),
                              style: AppTheme.sectionHeading(color: AppTheme.darkNavy),
                            ),
                          ),
                        ],
                      )),
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TravellerPlanTripScreen(data: widget.data),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Customize',
                              style: AppTheme.button(fontSize: 12, color: AppTheme.primaryOrange),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.arrow_forward_rounded, size: 12, color: AppTheme.primaryOrange),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TravellerPlanTripScreen(data: widget.data),
                      ),
                    ),
                    child: Container(
                      height: 196,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF162544).withValues(alpha: 0.18),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Full-bleed scenic photo background
                            AppImage(planBanner.image),
                            // Deep navy to warm sunset gradient overlay
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    const Color(0xFF0F1B33).withValues(alpha: 0.88),
                                    const Color(0xFF162544).withValues(alpha: 0.68),
                                    const Color(0xFFB45309).withValues(alpha: 0.42),
                                  ],
                                ),
                              ),
                            ),
                            // Foreground content
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top badge row
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (planBanner.badge.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.18),
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(
                                              color: Colors.white.withValues(alpha: 0.28),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.auto_awesome_rounded,
                                                color: Color(0xFFFFD180),
                                                size: 12,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                planBanner.badge,
                                                style: AppTheme.label(
                                                  fontSize: 9.5,
                                                  color: Colors.white,
                                                  letterSpacing: 0.8,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      else
                                        const SizedBox.shrink(),
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.18),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.28),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.explore_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  // Title & subtitle
                                  Text(
                                    planBanner.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.sectionHeading(color: Colors.white),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    planBanner.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.body(
                                      fontSize: 11.5,
                                      color: Colors.white.withValues(alpha: 0.86),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // Bottom quick duration chips + Start CTA
                                  Row(
                                    children: [
                                      _buildBannerDayPill('1D', 1),
                                      const SizedBox(width: 6),
                                      _buildBannerDayPill('2D', 2),
                                      const SizedBox(width: 6),
                                      _buildBannerDayPill('3D', 3),
                                      const SizedBox(width: 6),
                                      _buildBannerDayPill('5D', 5),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: AppTheme.primaryGradient,
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.primaryRed.withValues(alpha: 0.35),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Plan Now',
                                              style: AppTheme.button(
                                                fontSize: 12,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.arrow_forward_rounded,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                          ],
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
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        ),
      ),

      // 7. BOTTOM NAVIGATION BAR - Floating Scooped Pill Bar
      bottomNavigationBar: Container(
        color: Colors.transparent,
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.of(context).padding.bottom + 8,
        ),
        child: SizedBox(
          height: 64,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // 1. Curved Scooped Pill Background
              Positioned.fill(
                child: CustomPaint(
                  painter: _CurvedNotchedPillPainter(
                    backgroundColor: const Color(0xFFFBF4ED),
                    borderColor: const Color(0xFFEDD5B8),
                  ),
                ),
              ),

              // 2. Navigation Items Row
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(
                      child: _buildNavItem(
                        index: 0,
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: 'Home',
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        index: 1,
                        icon: Icons.favorite_border_rounded,
                        activeIcon: Icons.favorite_rounded,
                        label: 'Wishlist',
                      ),
                    ),

                    // Center gap for circular button
                    const SizedBox(width: 58),

                    Expanded(
                      child: _buildNavItem(
                        index: 3,
                        icon: Icons.smart_display_outlined,
                        activeIcon: Icons.smart_display_rounded,
                        label: 'Reels',
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        index: 4,
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        label: 'Profile',
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Central Emergency / Safety Button with Shield & Exclamation
              Positioned(
                top: -14,
                child: GestureDetector(
                  onTap: () => _onBottomNavTapped(2),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF5E36), Color(0xFFE53935)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE53935).withValues(alpha: 0.38),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.shield_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 3.2,
                                  height: 8.5,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE53935),
                                    borderRadius: BorderRadius.circular(1.5),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  width: 3.2,
                                  height: 3.2,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE53935),
                                    shape: BoxShape.circle,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBannerDayPill(String label, int days) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TravellerPlanTripScreen(
            data: widget.data,
            initialDays: days,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.30),
          ),
        ),
        child: Text(
          label,
          style: AppTheme.label(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = _selectedNavIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onBottomNavTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          index == 3
              ? ReelsShortsIcon(
                  color: isSelected ? AppTheme.darkNavy : AppTheme.slateText,
                  filled: isSelected,
                  size: 22,
                )
              : Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected ? AppTheme.darkNavy : AppTheme.slateText,
                  size: 22,
                ),
                                                                const SizedBox(height: 3),
          Text(
            label,
            style: AppTheme.navLabel(color: isSelected ? AppTheme.darkNavy : AppTheme.slateText),
          ),
          const SizedBox(height: 2),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryOrange : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  /// Spreads the categories over the width, or scrolls if there are too many.
  Widget _buildCategoryRow(List<HomeItem> categories) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth - 26),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final item in categories)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _buildCategory(item),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategory(HomeItem item) {
    final color = categoryColor(item.color);
    final isSelected = _selectedCategory == item;
    return GestureDetector(
      onTap: () => _openCategory(item),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withValues(alpha: 0.12)
                  : AppTheme.inputBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? color : AppTheme.softBorder,
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFDC9566).withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: item.image.isEmpty
                ? Icon(categoryIcon(item.icon), color: color, size: 24)
                : AppImage(item.image),
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            style: AppTheme.label(
              color: isSelected ? AppTheme.darkNavy : AppTheme.slateText,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCategory(HomeItem item) async {
    final Widget page;
    if (item.link == 'plan_trip') {
      page = TravellerPlanTripScreen(data: widget.data);
    } else if (item.link == 'hotels') {
      page = const TravellerExploreMapScreen(
        initialFilter: MapPlace.hotelCategory,
      );
    } else if (item.link == 'explore' || item.link.startsWith('tag:')) {
      final tag = RemoteContent.map.content.value
          .tagName(item.link.replaceFirst('tag:', ''));
      page = TravellerExploreMapScreen(initialFilter: tag ?? 'All');
    } else {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${item.title} is coming soon',
            style: AppTheme.body(color: Colors.white),
          ),
          backgroundColor: AppTheme.darkNavy,
          duration: const Duration(milliseconds: 1400),
        ),
      );
      return;
    }
    setState(() => _selectedCategory = item);
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() => _selectedCategory = null);
  }

  /// Up to [perRow] cards fill the width. More than that scroll sideways, with
  /// the edge of the next card showing.
  Widget _buildCardRow({
    required List<HomeItem> items,
    required int perRow,
    required double gap,
    required Widget Function(HomeItem item) builder,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shown = items.length > perRow ? perRow + 0.3 : perRow;
        final width =
            (constraints.maxWidth - 32 - gap * (perRow - 1)) / shown;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, item) in items.indexed)
                Padding(
                  padding: EdgeInsets.only(left: index == 0 ? 0 : gap),
                  child: SizedBox(width: width, child: builder(item)),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecommendationCard(HomeItem item) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: GestureDetector(
        onTap: () => _openItem(item),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.offWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.softBorder),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFDC9566).withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left Image
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AppImage(
                  item.image,
                  width: 80,
                  height: 80,
                ),
              ),
              const SizedBox(width: 12),

              // Center content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.aiTitle(fontSize: 16, color: AppTheme.darkNavy),
                    ),
                    const SizedBox(height: 5),

                    // Category tags
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: item.tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3ECE4),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag,
                            style: AppTheme.label(
                              fontSize: 9.5,
                              color: AppTheme.slateText,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 5),

                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(fontSize: 11, color: AppTheme.slateText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Right Action Circle Button
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExperienceCard(HomeItem item) {
    return GestureDetector(
      onTap: () => _openItem(item),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.offWhite,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with Wishlist Heart
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                  child: AppImage(
                    item.image,
                    height: 100,
                    width: double.infinity,
                  ),
                ),
                if (item.isBookable)
                Positioned(
                  top: 8,
                  right: 8,
                  child: ValueListenableBuilder<List<WishlistDestination>>(
                    valueListenable: WishlistStore.instance.itemsNotifier,
                    builder: (_, __, ___) {
                      final saved = WishlistStore.instance.contains(item.name);
                      return GestureDetector(
                        onTap: () => _toggleWishlistItem(item),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.90),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: saved ? AppTheme.primaryRed : AppTheme.slateText,
                            size: 16,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            // Text Details
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.cardTitle(color: AppTheme.darkNavy),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(fontSize: 11, color: AppTheme.slateText),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (item.isBookable)
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(text: 'From ', style: AppTheme.body(
                                fontSize: 11,
                                color: AppTheme.slateText,
                              )),
                              TextSpan(
                                text: item.priceLabel,
                                style: AppTheme.price(color: AppTheme.primaryOrange),
                              ),
                            ],
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 14),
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

  Widget _buildCompactDestinationCard(HomeItem item) {
    return GestureDetector(
      onTap: () => _openItem(item),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.offWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.softBorder),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFDC9566).withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  child: AppImage(
                    item.image,
                    height: 60,
                    width: double.infinity,
                  ),
                ),
                if (item.isBookable)
                Positioned(
                  top: 4,
                  right: 4,
                  child: ValueListenableBuilder<List<WishlistDestination>>(
                    valueListenable: WishlistStore.instance.itemsNotifier,
                    builder: (_, __, ___) {
                      final saved = WishlistStore.instance.contains(item.name);
                      return GestureDetector(
                        onTap: () => _toggleWishlistItem(item),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.90),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: saved ? AppTheme.primaryRed : AppTheme.slateText,
                            size: 13,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.destinationName(fontSize: 12, color: AppTheme.darkNavy),
                  ),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.label(fontSize: 9, color: AppTheme.slateText),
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

class _CurvedNotchedPillPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;

  const _CurvedNotchedPillPainter({
    required this.backgroundColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = h / 2; // Pill radius
    final cx = w / 2;

    const double notchRadius = 32.0;
    const double s = 14.0; // Curve transition width

    final path = Path();
    // Start at top edge after left rounded end
    path.moveTo(r, 0);

    // Line to start of scoop
    path.lineTo(cx - notchRadius - s, 0);

    // Smooth entry into scoop down to center point
    path.cubicTo(
      cx - notchRadius - 4, 0,
      cx - notchRadius + 2, 25,
      cx, 25,
    );

    // Smooth exit from scoop back to top line
    path.cubicTo(
      cx + notchRadius - 2, 25,
      cx + notchRadius + 4, 0,
      cx + notchRadius + s, 0,
    );

    // Line to top-right corner
    path.lineTo(w - r, 0);

    // Right rounded cap (180 deg)
    path.arcToPoint(
      Offset(w - r, h),
      radius: Radius.circular(r),
      clockwise: true,
    );

    // Bottom straight line
    path.lineTo(r, h);

    // Left rounded cap (180 deg)
    path.arcToPoint(
      Offset(r, 0),
      radius: Radius.circular(r),
      clockwise: true,
    );

    path.close();

    // Soft drop shadow
    canvas.drawShadow(
      path,
      const Color(0xFFDC9566).withValues(alpha: 0.18),
      12,
      false,
    );

    // Fill background
    final fillPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Stroke border
    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _CurvedNotchedPillPainter oldDelegate) =>
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.borderColor != borderColor;
}

