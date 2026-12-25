import 'dart:math' show max;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../models/vizag_reels.dart';
import '../models/wishlist_store.dart';
import '../services/reel_videos.dart';
import '../services/remote_content.dart';
import '../theme/app_theme.dart';
import '../widgets/reel_details_sheet.dart';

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

  List<Destination> _destinations = const [];
  bool _muted = true;

  @override
  void initState() {
    super.initState();
    _readReels();
    RemoteContent.reels.content.addListener(_onReelsChanged);
    RemoteContent.reels.refresh();
  }

  void _readReels() {
    final now = DateTime.now();
    _destinations = [
      for (final d in RemoteContent.reels.content.value)
        if (d.endsAt == null || d.endsAt!.isAfter(now)) d,
    ];
    // The wishlist can change on other tabs, so it decides what is saved.
    for (final d in _destinations) {
      d.saved = WishlistStore.instance.contains(d.title);
    }
    _preloadNext();
  }

  /// Stays on the reel being watched if it is still in the feed.
  void _onReelsChanged() {
    final watching = _destinations.elementAtOrNull(_currentPage)?.key;
    setState(() {
      _readReels();
      final index = _destinations.indexWhere((d) => d.key == watching);
      _currentPage = index >= 0
          ? index
          : _currentPage.clamp(0, max(0, _destinations.length - 1));
    });
    if (_pageController.hasClients &&
        _pageController.page?.round() != _currentPage) {
      _pageController.jumpToPage(_currentPage);
    }
  }

  void _preloadNext() {
    final next = _destinations.elementAtOrNull(_currentPage + 1);
    if (next != null && next.hasVideoToDownload) {
      ReelVideos.preload(next.video!);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTheme.body(color: Colors.white, fontSize: 12.5),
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

  /// Moves on once a reel has played to the end. Returns false when it should
  /// replay instead: it is the last reel, or the user is already swiping.
  bool _advanceFrom(int index) {
    if (index != _currentPage ||
        index + 1 >= _destinations.length ||
        _pageController.position.isScrollingNotifier.value) {
      return false;
    }
    _scrollToPage(index + 1);
    return true;
  }

  @override
  void dispose() {
    RemoteContent.reels.content.removeListener(_onReelsChanged);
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
              _preloadNext();
            },
            itemBuilder: (context, index) {
              final destination = _destinations[index];
              return DestinationFeedCard(
                key: ValueKey(destination.key),
                destination: destination,
                isActive: _currentPage == index,
                showSwipeHint: index == 0 && _destinations.length > 1,
                muted: _muted,
                onToggleMute: () => setState(() => _muted = !_muted),
                onFinished: () => _advanceFrom(index),
                onToggleLike: () {
                  setState(() {
                    destination.liked = !destination.liked;
                    destination.likes += destination.liked ? 1 : -1;
                  });
                },
                onToggleSave: () {
                  final added = WishlistStore.instance.toggle(
                    WishlistDestination.guide(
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
                  _showSnack('Copied details for ${destination.title}');
                },
                onSelectTag: (tag) => _showSnack('Exploring #$tag'),
              );
            },
          ),

          // Empty state while there are no reels to show
          if (_destinations.isEmpty)
            Center(
              child: Text(
                'No reels yet',
                style: AppTheme.body(color: Colors.white70),
              ),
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
                  style: AppTheme.sectionHeading(color: Colors.white, letterSpacing: 0.3).copyWith(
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
  final bool showSwipeHint;
  final bool muted;
  final VoidCallback onToggleMute;

  /// Called when the video ends. Returns whether the feed moved on.
  final bool Function() onFinished;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleSave;
  final VoidCallback onToggleTrip;
  final VoidCallback onShare;
  final ValueChanged<String> onSelectTag;

  const DestinationFeedCard({
    super.key,
    required this.destination,
    required this.isActive,
    required this.showSwipeHint,
    required this.muted,
    required this.onToggleMute,
    required this.onFinished,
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

  VideoPlayerController? _video;
  bool _videoReady = false;
  bool _loadingVideo = false;
  bool _userPaused = false;
  bool _endHandled = false;
  bool _detailsOpen = false;

  bool _isDescriptionExpanded = false;
  String _selectedTag = '';

  @override
  void initState() {
    super.initState();
    _selectedTag = widget.destination.tags.firstOrNull ?? '';
    _loadVideo();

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

  /// Loads the reel's video. The poster image stays up if it can't be played.
  Future<void> _loadVideo() async {
    final path = widget.destination.video;
    if (path == null || _loadingVideo || _videoReady) return;
    _loadingVideo = true;
    // Don't stop the traveller's own music for a muted reel.
    final options = VideoPlayerOptions(mixWithOthers: true);
    VideoPlayerController? controller;
    try {
      if (path.startsWith('http')) {
        final file = await ReelVideos.file(path);
        if (!mounted) return;
        controller = VideoPlayerController.file(
          file,
          videoPlayerOptions: options,
        );
      } else {
        controller = VideoPlayerController.asset(
          path,
          videoPlayerOptions: options,
        );
      }
      _video = controller;
      await controller.initialize();
      if (!mounted) return;
      await controller.setVolume(widget.muted ? 0 : 1);
      if (!mounted) return;
      setState(() => _videoReady = true);
      controller.addListener(_onVideoTick);
      _syncPlayback();
    } catch (e) {
      debugPrint('Reel video failed to load: $e');
      // Free it, so swiping back to this reel can try again.
      if (mounted) {
        _video = null;
        controller?.dispose();
      }
    } finally {
      _loadingVideo = false;
      if (mounted) setState(() {});
    }
  }

  void _syncPlayback() {
    if (!_videoReady) return;
    if (widget.isActive && !_userPaused) {
      _video!.play();
    } else {
      _video!.pause();
    }
  }

  void _onVideoTick() {
    final completed = _video!.value.isCompleted;
    if (!completed) {
      _endHandled = false;
      return;
    }
    if (_endHandled || !widget.isActive) return;
    _endHandled = true;
    // Don't move on while the traveller is reading about this place.
    final reading = _detailsOpen || _isDescriptionExpanded;
    if (reading || !widget.onFinished()) {
      _video!.play(); // Restarts from the beginning once it has ended.
    }
  }

  void _togglePlay() {
    if (!_videoReady) return;
    setState(() => _userPaused = !_userPaused);
    _syncPlayback();
  }

  Future<void> _openDetails() async {
    _detailsOpen = true;
    await showReelDetailsSheet(
      context,
      destination: widget.destination,
      onToggleTrip: widget.onToggleTrip,
    );
    _detailsOpen = false;
  }

  @override
  void didUpdateWidget(covariant DestinationFeedCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_videoReady && oldWidget.muted != widget.muted) {
      _video!.setVolume(widget.muted ? 0 : 1);
    }
    if (oldWidget.isActive != widget.isActive) {
      _userPaused = false;
      _syncPlayback();
      if (widget.isActive) _loadVideo();
    }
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
    _video?.dispose();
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

    Widget imageError(BuildContext context, Object error, StackTrace? stack) =>
        Container(
          color: const Color(0xFF1C1917),
          alignment: Alignment.center,
          child: Text(
            item.title,
            style: AppTheme.cardTitle(color: Colors.white70, fontSize: 16),
          ),
        );
    final Widget poster = item.imageUrl.startsWith('http')
        ? CachedNetworkImage(
            imageUrl: item.imageUrl,
            fit: BoxFit.cover,
            memCacheWidth: 1200,
            placeholder: (_, _) => const ColoredBox(color: Color(0xFF1C1917)),
            errorWidget: (context, _, error) =>
                imageError(context, error, null),
          )
        : Image.asset(
            item.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: imageError,
          );
    final Widget backgroundMedia = _videoReady
        ? FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: _video!.value.size.width,
              height: _video!.value.size.height,
              child: VideoPlayer(_video!),
            ),
          )
        : poster;

    return Stack(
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

        // Tap to pause, double-tap to like. Kept below the buttons so they
        // don't wait for a possible second tap.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _togglePlay,
            onDoubleTap: _triggerDoubleTapLike,
          ),
        ),

        // Shown while a new video downloads
        if (_loadingVideo && item.hasVideoToDownload)
          const IgnorePointer(
            child: Center(
              child: SizedBox(
                width: 34,
                height: 34,
                child: CircularProgressIndicator(
                  color: Colors.white70,
                  strokeWidth: 2.5,
                ),
              ),
            ),
          ),

        // Paused indicator
        if (_videoReady && _userPaused)
          IgnorePointer(
            child: Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.42),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.24),
                  ),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
            ),
          ),

        // Sound toggle, below the header
        if (_videoReady)
          Positioned(
            top: topInset + 58,
            right: 16,
            child: Semantics(
              button: true,
              label: widget.muted ? 'Turn sound on' : 'Mute',
              child: GestureDetector(
                onTap: widget.onToggleMute,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.36),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Icon(
                    widget.muted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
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
        if (widget.showSwipeHint)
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
                      style: AppTheme.body(color: Colors.white70, fontSize: 11),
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
                            style: AppTheme.body(
                              color: Colors.white.withValues(alpha: 0.94),
                              fontSize: 12,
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
                      style: AppTheme.destinationTitle(
                        color: Colors.white,
                        fontSize: 23,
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
                              style: AppTheme.body(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 12.5,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isDescriptionExpanded ? 'Show less' : 'more',
                              style: AppTheme.button(
                                color: Colors.white.withValues(alpha: 0.68),
                                fontSize: 12,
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
              if (item.tags.isNotEmpty)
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
                            style: AppTheme.label(color: Colors.white),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              if (item.hasDetails) ...[
                const SizedBox(height: 12),
                _ExplorePlaceButton(onTap: _openDetails),
              ],
            ],
          ),
        ),

        // 7. Playback progress
        if (_videoReady)
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomInset + 8,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 2.5,
                child: VideoProgressIndicator(
                  _video!,
                  allowScrubbing: false,
                  padding: EdgeInsets.zero,
                  colors: VideoProgressColors(
                    playedColor: AppTheme.primaryOrange,
                    bufferedColor: Colors.white.withValues(alpha: 0.24),
                    backgroundColor: Colors.white.withValues(alpha: 0.24),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Glass button that opens the full place details
class _ExplorePlaceButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ExplorePlaceButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.26)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Explore this place',
                style: AppTheme.button(color: Colors.white, fontSize: 13.5),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 17,
              ),
            ],
          ),
        ),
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
            style: AppTheme.label(color: Colors.white, fontSize: 10.5).copyWith(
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
