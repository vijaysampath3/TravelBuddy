import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/wishlist_store.dart';
import '../theme/app_theme.dart';

/// Data Model for Vizag Tourist Destinations in Reels Feed
class Destination {
  final int id;
  final String location;
  final String title;
  final String description;
  final String imageUrl;
  final bool isAnimatedReel;
  final List<String> tags;
  int likes;
  bool liked;
  bool saved;
  bool addedToTrip;

  Destination({
    required this.id,
    required this.location,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.isAnimatedReel = false,
    required this.tags,
    required this.likes,
    this.liked = false,
    this.saved = false,
    this.addedToTrip = false,
  });
}

/// Vertically Scrollable Instagram Reels-Style Destination Feed
class TravellerReelsView extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const TravellerReelsView({
    super.key,
    this.onBackToHome,
  });

  @override
  State<TravellerReelsView> createState() => _TravellerReelsViewState();
}

class _TravellerReelsViewState extends State<TravellerReelsView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Curated Top 10 Visakhapatnam (Vizag) Tourist Visiting Places
  late final List<Destination> _destinations = [
    Destination(
      id: 1,
      location: 'Rushikonda, Visakhapatnam',
      title: 'Rushikonda Beach',
      description:
          'Golden sands, clear emerald waters, and thrilling water sports make Rushikonda a Blue Flag certified must-visit beach in Vizag. Enjoy jet skiing, speed boating, kayaking, parasailing, and scenic coastal walks along the Bay of Bengal from sunrise to sunset.',
      imageUrl:
          'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=85',
      likes: 4820,
      liked: true,
      tags: ['Blue Flag Beach', 'Water Sports', 'Adventure'],
    ),
    Destination(
      id: 2,
      location: 'MVP Colony Hilltop, Visakhapatnam',
      title: 'Kailasagiri Hill Park',
      description:
          'Perched 360 feet above sea level, Kailasagiri offers sweeping 360-degree panoramic views of the Vizag coastline and city skyline. Home to the iconic 40-foot Shiva-Parvati statues, a scenic ropeway cable car, floral clock, and circular toy train ride.',
      imageUrl:
          'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=900&q=85',
      likes: 5310,
      saved: true,
      tags: ['Hilltop View', 'Ropeway', 'Family Park'],
    ),
    Destination(
      id: 3,
      location: 'RK Beach Road, Visakhapatnam',
      title: 'INS Kurusura Submarine Museum',
      description:
          'Step inside a real decommissioned Kalvari-class Soviet-built submarine preserved right on the golden sands of Ramakrishna Beach. Discover how Indian Navy submariners lived and operated deep underwater through authentic control rooms, torpedoes, and sonar gear.',
      imageUrl:
          'https://images.unsplash.com/photo-1544551763-46a013bb70d5?auto=format&fit=crop&w=900&q=85',
      likes: 6190,
      tags: ['Naval Heritage', 'Submarine', 'RK Beach'],
    ),
    Destination(
      id: 4,
      location: 'Beach Road, Visakhapatnam',
      title: 'Ramakrishna (RK) Beach',
      description:
          'The vibrant coastal heart of Visakhapatnam stretching along the Bay of Bengal. Famous for breezy evening strolls, street-side muri mixture, the Victory at Sea War Memorial, TU-142 Aircraft Museum, and bustling cultural life right by the waves.',
      isAnimatedReel: true,
      imageUrl:
          'https://images.unsplash.com/photo-1519046904884-53103b34b206?auto=format&fit=crop&w=900&q=85',
      likes: 7450,
      liked: true,
      saved: true,
      tags: ['Iconic Coast', 'Street Food', 'Sunset Walk'],
    ),
    Destination(
      id: 5,
      location: 'Yarada Village, Visakhapatnam',
      title: 'Yarada Beach',
      description:
          "Tucked away behind lush green hills and Dolphin's Nose, Yarada Beach is a secluded, pristine cove with soft golden sands and dramatic rocky cliffs. Drive through winding forested ghat roads to reach one of Andhra Pradesh's cleanest and most peaceful shores.",
      imageUrl:
          'https://images.unsplash.com/photo-1506929562872-bb421503ef21?auto=format&fit=crop&w=900&q=85',
      likes: 3980,
      tags: ['Hidden Gem', 'Scenic Drive', 'Secluded'],
    ),
    Destination(
      id: 6,
      location: 'Ananthagiri Hills, Near Vizag',
      title: 'Borra Caves',
      description:
          "Located in the Ananthagiri hills of the Araku Valley circuit, these million-year-old karstic limestone caves descend 80 meters deep. Illuminated stalactites and stalagmites form natural sculptures inside one of India's largest and deepest cave systems.",
      imageUrl:
          'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=900&q=85',
      likes: 5640,
      tags: ['Natural Wonder', 'Limestone Caves', 'Trekking'],
    ),
    Destination(
      id: 7,
      location: 'Eastern Ghats, Visakhapatnam District',
      title: 'Araku Valley',
      description:
          'A breathtaking hill station nestled in the Eastern Ghats at 3,000 feet, renowned for its aromatic organic coffee plantations, misty valleys, tribal heritage museums, and the legendary Vistadome train journey passing through 58 tunnels and bridges.',
      imageUrl:
          'https://images.unsplash.com/photo-1593693397690-362cb9666fc2?auto=format&fit=crop&w=900&q=85',
      likes: 8920,
      liked: true,
      saved: true,
      tags: ['Hill Station', 'Coffee Estates', 'Vistadome'],
    ),
    Destination(
      id: 8,
      location: 'Simhachalam Hill, Visakhapatnam',
      title: 'Simhachalam Temple',
      description:
          'Ancient 11th-century Kalinga-style stone temple dedicated to Sri Varaha Lakshmi Narasimha Swamy, perched amidst lush wooded hills. Admire intricate black-granite carvings, pillared mandapams, and serene spiritual heritage overlooking the city.',
      imageUrl:
          'https://images.unsplash.com/photo-1582510003544-4d00b7f74220?auto=format&fit=crop&w=900&q=85',
      likes: 6730,
      tags: ['Heritage', 'Architecture', 'Spiritual'],
    ),
    Destination(
      id: 9,
      location: 'Bheemunipatnam Road, Visakhapatnam',
      title: 'Thotlakonda Buddhist Complex',
      description:
          'Dating back to the 2nd century BCE, this serene hilltop archaeological complex overlooks the sparkling Bay of Bengal. Explore ancient stone stupas, chaityas, viharas, and rock-cut cisterns where Hinayana Buddhism once flourished along the coast.',
      imageUrl:
          'https://images.unsplash.com/photo-1528127269322-539801943592?auto=format&fit=crop&w=900&q=85',
      likes: 3420,
      tags: ['2nd Century BCE', 'Ocean View', 'History'],
    ),
    Destination(
      id: 10,
      location: 'Seethammadhara, Visakhapatnam',
      title: 'Indira Gandhi Zoological Park',
      description:
          'Set amidst the Kambalakonda Reserve Forest hills, this expansive 625-acre zoological park is surrounded by Eastern Ghats greenery on three sides and the Bay of Bengal on the fourth. Spot Royal Bengal tigers, Asiatic lions, elephants, and exotic birds.',
      imageUrl:
          'https://images.unsplash.com/photo-1474511320723-9a56873867b5?auto=format&fit=crop&w=900&q=85',
      likes: 4150,
      tags: ['Wildlife', 'Eco Park', 'Kambalakonda'],
    ),
  ];

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTheme.sans(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w500),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1C1917).withValues(alpha: 0.92),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 92,
          left: 44,
          right: 44,
        ),
        duration: const Duration(milliseconds: 1700),
      ),
    );
  }

  void _scrollToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ColoredBox(
      color: const Color(0xFF0C0A09),
      child: Stack(
        children: [
          // 1. Vertical Snap-Scrolling PageView (Instagram Reels style)
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: _destinations.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final destination = _destinations[index];
              return DestinationFeedCard(
                destination: destination,
                isActive: _currentPage == index,
                isFirst: index == 0,
                onToggleLike: () {
                  setState(() {
                    destination.liked = !destination.liked;
                    destination.likes += destination.liked ? 1 : -1;
                  });
                },
                onToggleSave: () {
                  final added = WishlistStore.instance.toggle(
                    WishlistDestination(
                      title: destination.title,
                      subtitle: destination.location,
                      imagePath: destination.imageUrl,
                    ),
                  );
                  setState(() => destination.saved = added);
                  _showSnack(
                    added
                        ? 'Saved ${destination.title} to Wishlist'
                        : 'Removed from Wishlist',
                  );
                },
                onToggleTrip: () {
                  setState(
                    () => destination.addedToTrip = !destination.addedToTrip,
                  );
                  _showSnack(
                    destination.addedToTrip
                        ? 'Added ${destination.title} to your Vizag Trip'
                        : 'Removed from Trip',
                  );
                },
                onShare: () {
                  Clipboard.setData(
                    ClipboardData(
                      text:
                          'Check out ${destination.title} in ${destination.location} on Travel Buddy!',
                    ),
                  );
                  _showSnack('Link copied for ${destination.title}');
                },
                onSelectTag: (tag) => _showSnack('Exploring #$tag'),
              );
            },
          ),

          // 2. Floating Top Header Bar
          Positioned(
            top: topPadding + 8,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _HeaderGlassButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: widget.onBackToHome ?? () => _scrollToPage(0),
                ),
                Text(
                  'Travel Buddy',
                  style: AppTheme.serif(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ).copyWith(
                    shadows: const [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 12,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                _HeaderGlassButton(
                  icon: Icons.more_vert_rounded,
                  onTap: () => _showSnack('Feed Preferences & Filter Options'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual Full-Screen Destination Card with Instagram Reels Layout & Double-Tap Heart
class DestinationFeedCard extends StatefulWidget {
  final Destination destination;
  final bool isActive;
  final bool isFirst;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleSave;
  final VoidCallback onToggleTrip;
  final VoidCallback onShare;
  final ValueChanged<String> onSelectTag;

  const DestinationFeedCard({
    super.key,
    required this.destination,
    required this.isActive,
    required this.isFirst,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onToggleTrip,
    required this.onShare,
    required this.onSelectTag,
  });

  @override
  State<DestinationFeedCard> createState() => _DestinationFeedCardState();
}

class _DestinationFeedCardState extends State<DestinationFeedCard>
    with TickerProviderStateMixin {
  late final AnimationController _reelMotionController;
  late final Animation<double> _reelScaleAnimation;

  late final AnimationController _heartAnimController;
  late final Animation<double> _heartScale;
  late final Animation<double> _heartOpacity;
  bool _showHeartBurst = false;

  bool _isDescriptionExpanded = false;
  String _selectedTag = '';

  @override
  void initState() {
    super.initState();
    _selectedTag = widget.destination.tags.first;

    _reelMotionController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _reelScaleAnimation = Tween<double>(begin: 1.0, end: 1.14).animate(
      CurvedAnimation(parent: _reelMotionController, curve: Curves.easeInOut),
    );

    if (widget.destination.isAnimatedReel && widget.isActive) {
      _reelMotionController.repeat(reverse: true);
    }

    _heartAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.4, end: 1.25), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(parent: _heartAnimController, curve: Curves.easeOut));
    _heartOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 35),
    ]).animate(_heartAnimController);

    _heartAnimController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _showHeartBurst = false);
      }
    });
  }

  @override
  void didUpdateWidget(covariant DestinationFeedCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.destination.isAnimatedReel) {
      if (widget.isActive && !_reelMotionController.isAnimating) {
        _reelMotionController.repeat(reverse: true);
      } else if (!widget.isActive && _reelMotionController.isAnimating) {
        _reelMotionController.stop();
      }
    }
  }

  @override
  void dispose() {
    _reelMotionController.dispose();
    _heartAnimController.dispose();
    super.dispose();
  }

  void _triggerDoubleTapLike() {
    if (!widget.destination.liked) {
      widget.onToggleLike();
    }
    setState(() => _showHeartBurst = true);
    _heartAnimController.forward(from: 0);
  }

  String _formatCount(int num) {
    if (num >= 1000) {
      final formatted = (num / 1000).toStringAsFixed(1);
      return '${formatted.endsWith('.0') ? formatted.substring(0, formatted.length - 2) : formatted}K';
    }
    return num.toString();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.destination;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final topInset = MediaQuery.of(context).padding.top;

    final Widget backgroundMedia = Image.network(
      item.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFF1C1917),
        alignment: Alignment.center,
        child: Text(
          item.title,
          style: AppTheme.sans(color: Colors.white70, fontSize: 18),
        ),
      ),
    );

    return GestureDetector(
      onDoubleTap: _triggerDoubleTapLike,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Background Photo / Ken Burns Motion
          if (item.isAnimatedReel)
            ScaleTransition(scale: _reelScaleAnimation, child: backgroundMedia)
          else
            backgroundMedia,

          // 2. Smooth Top & Bottom Gradient Scrims (Instagram Reels style)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.48),
                  Colors.transparent,
                  Colors.black.withValues(
                    alpha: _isDescriptionExpanded ? 0.85 : 0.65,
                  ),
                  Colors.black.withValues(alpha: 0.94),
                ],
                stops: const [0.0, 0.34, 0.68, 1.0],
              ),
            ),
          ),

          // 3. Double-tap Heart Burst
          if (_showHeartBurst)
            Center(
              child: FadeTransition(
                opacity: _heartOpacity,
                child: ScaleTransition(
                  scale: _heartScale,
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 92,
                    shadows: [
                      Shadow(color: Colors.black38, blurRadius: 24),
                    ],
                  ),
                ),
              ),
            ),

          // 4. Swipe Up Hint on First Slide
          if (widget.isFirst)
            Positioned(
              top: topInset + 64,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.36),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.keyboard_double_arrow_up_rounded,
                        color: Colors.white70,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Swipe up to explore',
                        style: AppTheme.sans(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 5. Sleek Unboxed Right-Side Action Column (Instagram Reels Style)
          Positioned(
            right: 12,
            bottom: bottomInset + 120,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ReelsActionButton(
                  icon: item.addedToTrip
                      ? Icons.event_available_rounded
                      : Icons.event_rounded,
                  label: item.addedToTrip ? 'Added' : 'Trip',
                  bgColor: item.addedToTrip
                      ? const Color(0xFF059669)
                      : AppTheme.primaryOrange,
                  iconColor: Colors.white,
                  isHighlighted: true,
                  onTap: widget.onToggleTrip,
                ),
                const SizedBox(height: 16),
                _ReelsActionButton(
                  icon: item.liked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: _formatCount(item.likes),
                  bgColor: Colors.black.withValues(alpha: 0.30),
                  iconColor: item.liked ? const Color(0xFFFF4D4F) : Colors.white,
                  onTap: widget.onToggleLike,
                ),
                const SizedBox(height: 16),
                _ReelsActionButton(
                  icon: item.saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  label: item.saved ? 'Saved' : 'Save',
                  bgColor: Colors.black.withValues(alpha: 0.30),
                  iconColor: item.saved ? AppTheme.primaryOrange : Colors.white,
                  onTap: widget.onToggleSave,
                ),
                const SizedBox(height: 16),
                _ReelsActionButton(
                  icon: Icons.near_me_outlined,
                  label: 'Share',
                  bgColor: Colors.black.withValues(alpha: 0.30),
                  iconColor: Colors.white,
                  onTap: widget.onShare,
                ),
              ],
            ),
          ),

          // 6. Bottom Stacked Info & Tag Chips (Pinned cleanly right above bottom nav bar)
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomInset + 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Text block cleared from right action column
                Padding(
                  padding: const EdgeInsets.only(right: 68),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Clean Location Row
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: AppTheme.primaryOrange,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.sans(
                                color: Colors.white.withValues(alpha: 0.94),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ).copyWith(
                                shadows: const [
                                  Shadow(
                                    color: Colors.black54,
                                    blurRadius: 6,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Serif Destination Title
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.serif(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          height: 1.15,
                        ).copyWith(
                          shadows: const [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 10,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Clickable Expandable Caption
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isDescriptionExpanded = !_isDescriptionExpanded;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: _isDescriptionExpanded
                              ? const EdgeInsets.all(10)
                              : EdgeInsets.zero,
                          decoration: _isDescriptionExpanded
                              ? BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.16),
                                  ),
                                )
                              : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.description,
                                maxLines: _isDescriptionExpanded ? 10 : 2,
                                overflow: _isDescriptionExpanded
                                    ? TextOverflow.visible
                                    : TextOverflow.ellipsis,
                                style: AppTheme.sans(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontSize: 12.5,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _isDescriptionExpanded ? 'Show less' : 'more',
                                style: AppTheme.sans(
                                  color: Colors.white.withValues(alpha: 0.68),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Horizontal Category Tag Chips with clean right fade
                SizedBox(
                  height: 32,
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.90, 1.0],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.dstIn,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(right: 24),
                      itemCount: item.tags.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final tag = item.tags[idx];
                        final isSelected = _selectedTag == tag;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedTag = tag);
                            widget.onSelectTag(tag);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient:
                                  isSelected ? AppTheme.primaryGradient : null,
                              color: isSelected
                                  ? null
                                  : Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(20),
                              border: isSelected
                                  ? null
                                  : Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.20),
                                    ),
                            ),
                            child: Text(
                              tag,
                              style: AppTheme.sans(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Top Header Circular Button (matches app aesthetic cleanly over dark/photo bg)
class _HeaderGlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderGlassButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFFBF4ED).withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: AppTheme.darkNavy, size: 20),
      ),
    );
  }
}

/// Sleek Instagram Reels-Style Right Action Button
class _ReelsActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color iconColor;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _ReelsActionButton({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.iconColor,
    this.isHighlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: isHighlighted
                  ? null
                  : Border.all(color: Colors.white.withValues(alpha: 0.22)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 21),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.sans(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ).copyWith(
              shadows: const [
                Shadow(
                  color: Colors.black87,
                  blurRadius: 6,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
