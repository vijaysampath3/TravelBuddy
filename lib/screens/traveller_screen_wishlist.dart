import 'package:flutter/material.dart';
import '../models/trip_cart_item.dart';
import '../models/wishlist_store.dart';
import '../theme/app_theme.dart';
import '../widgets/reel_details_sheet.dart';
import 'traveller_place_options_screen.dart';

class TravellerWishlistScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;

  const TravellerWishlistScreen({
    super.key,
    this.onBackToHome,
  });

  Widget _buildImage(String imagePath) {
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        width: 88,
        height: 88,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 88,
          height: 88,
          color: AppTheme.iconBoxBg,
          child: const Icon(Icons.landscape_rounded,
              color: AppTheme.primaryOrange),
        ),
      );
    }
    return Image.asset(
      imagePath,
      width: 88,
      height: 88,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: 88,
        height: 88,
        color: AppTheme.iconBoxBg,
        child: const Icon(Icons.landscape_rounded,
            color: AppTheme.primaryOrange),
      ),
    );
  }

  Future<void> _openPlace(
    BuildContext context,
    WishlistDestination dest,
  ) async {
    if (dest.isGuide) {
      await openPlaceGuide(
        context,
        title: dest.title,
        showMessage: (message) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message, style: AppTheme.sans(color: Colors.white)),
              backgroundColor: AppTheme.darkNavy,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              duration: const Duration(milliseconds: 1700),
            ),
          );
        },
      );
      return;
    }
    final added = await Navigator.of(context).push<TripCartItem>(
      MaterialPageRoute(
        builder: (_) => TravellerPlaceOptionsScreen(
          title: dest.title,
          categorySubtitle: dest.subtitle,
          imagePath: dest.imagePath.startsWith('http')
              ? 'assets/images/booking_rushikonda.png'
              : dest.imagePath,
          adultPrice: dest.adultPrice,
          childPrice: dest.childPrice,
          duration: dest.duration,
          rating: dest.rating,
        ),
      ),
    );
    if (added != null && context.mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Added ${added.title} (${added.dateLabel}) to Cart!',
            style: AppTheme.sans(color: Colors.white),
          ),
          backgroundColor: AppTheme.darkNavy,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return ColoredBox(
      color: const Color(0xFFFAEEE2),
      child: SafeArea(
        bottom: false,
        child: ValueListenableBuilder<List<WishlistDestination>>(
          valueListenable: WishlistStore.instance.itemsNotifier,
          builder: (context, items, _) {
            return Column(
              children: [
                // 1. HEADER
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onBackToHome ?? () => Navigator.maybePop(context),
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
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppTheme.primaryOrange,
                            size: 20,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'My Wishlist',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.serif(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E6),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFAD7BF)),
                        ),
                        child: Text(
                          '${items.length} Saved',
                          style: AppTheme.sans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. BODY
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                                32, 0, 32, bottomInset + 32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 82,
                                  height: 82,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFECE0),
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: AppTheme.softBorder),
                                  ),
                                  child: const Icon(
                                    Icons.favorite_border_rounded,
                                    color: AppTheme.primaryOrange,
                                    size: 40,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No Saved Destinations Yet',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.serif(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkNavy,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap the heart icon on any place in Home, Place Details, or Reels to save your favorite Vizag spots here.',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.sans(
                                    fontSize: 12.5,
                                    height: 1.45,
                                    color: AppTheme.slateText,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                GestureDetector(
                                  onTap: onBackToHome,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 13),
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.primaryGradient,
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppTheme.primaryRed
                                              .withValues(alpha: 0.25),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      'Explore Places →',
                                      style: AppTheme.sans(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                              16, 4, 16, bottomInset + 24),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final dest = items[index];
                            return GestureDetector(
                              onTap: () => _openPlace(context, dest),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFBF7),
                                  borderRadius: BorderRadius.circular(18),
                                  border:
                                      Border.all(color: AppTheme.softBorder),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFDC9566)
                                          .withValues(alpha: 0.09),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: _buildImage(dest.imagePath),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  dest.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTheme.serif(
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppTheme.darkNavy,
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  WishlistStore.instance
                                                      .remove(dest.title);
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Removed ${dest.title} from Wishlist',
                                                        style: AppTheme.sans(
                                                            color:
                                                                Colors.white),
                                                      ),
                                                      backgroundColor:
                                                          AppTheme.darkNavy,
                                                      duration: const Duration(
                                                          seconds: 1),
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(5),
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Color(0xFFFEE2E2),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.favorite_rounded,
                                                    color: AppTheme.primaryRed,
                                                    size: 16,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            dest.subtitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.sans(
                                              fontSize: 11.5,
                                              color: AppTheme.slateText,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Flexible(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                    dest.isGuide
                                                        ? 'Travel guide'
                                                        : 'From ₹${dest.adultPrice}',
                                                    maxLines: 1,
                                                    style: AppTheme.sans(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: AppTheme
                                                          .primaryOrange,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 5),
                                                decoration: BoxDecoration(
                                                  gradient:
                                                      AppTheme.primaryGradient,
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                                child: Text(
                                                  dest.isGuide
                                                      ? 'View →'
                                                      : 'Options →',
                                                  maxLines: 1,
                                                  style: AppTheme.sans(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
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
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
