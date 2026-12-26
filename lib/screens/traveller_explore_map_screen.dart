import 'dart:math' show Point;
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../models/home_content.dart' show rupees;
import '../models/map_content.dart';
import '../models/trip_cart_item.dart';
import '../models/wishlist_store.dart';
import '../services/remote_content.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/app_image.dart';
import '../widgets/place_details_sheet.dart';
import '../widgets/reel_details_sheet.dart';
import 'traveller_place_options_screen.dart';

class TravellerExploreMapScreen extends StatefulWidget {
  /// The filter chip selected when the map opens, e.g. 'Hotels'.
  final String initialFilter;

  const TravellerExploreMapScreen({super.key, this.initialFilter = 'All'});

  @override
  State<TravellerExploreMapScreen> createState() =>
      _TravellerExploreMapScreenState();
}

class _TravellerExploreMapScreenState extends State<TravellerExploreMapScreen> {
  /// Free, API-key-less OpenStreetMap vector tile style hosted by OpenFreeMap
  /// (avoids OSM volunteer tile server 403 blocks on mobile apps).
  static const String _osmStyleUrl =
      'https://tiles.openfreemap.org/styles/liberty';

  final TextEditingController _searchCtrl = TextEditingController();
  final PageController _cardPageCtrl = PageController(viewportFraction: 0.86);

  MapLibreMapController? _mapController;
  final Map<String, MapPlace> _circleToPlace = {};
  final Map<String, Circle> _placeIdToCircle = {};

  late String _selectedFilter = widget.initialFilter;
  String? _highlightedId;
  bool _syncRunning = false;
  bool _syncRequested = false;
  int _selectedIndex = 0;
  bool _mapReady = false;
  double _currentZoom = 12.2;

  MapContent get _content => RemoteContent.map.content.value;

  @override
  void initState() {
    super.initState();
    RemoteContent.map.content.addListener(_onContentChanged);
    RemoteContent.map.refresh();
  }

  void _onContentChanged() {
    setState(() {
      if (!_content.filters.contains(_selectedFilter)) _selectedFilter = 'All';
      _selectedIndex = 0;
    });
    if (_cardPageCtrl.hasClients) _cardPageCtrl.jumpToPage(0);
    _syncMarkers();
  }

  List<MapPlace> get _filteredPlaces {
    final query = _searchCtrl.text.trim().toLowerCase();
    return [..._content.places, ..._content.hotels].where((place) {
      // Hotels would crowd out the sights under 'All', so there they only
      // appear when searched for.
      final matchesFilter = _selectedFilter == 'All'
          ? !place.isHotel || query.isNotEmpty
          : place.category == _selectedFilter;
      final matchesQuery = query.isEmpty ||
          place.name.toLowerCase().contains(query) ||
          place.subtitle.toLowerCase().contains(query) ||
          place.category.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    RemoteContent.map.content.removeListener(_onContentChanged);
    _searchCtrl.dispose();
    _cardPageCtrl.dispose();
    super.dispose();
  }

  Future<void> _onMapCreated(MapLibreMapController controller) async {
    _mapController = controller;
    controller.onCircleTapped.add(_onCircleTapped);
  }

  Future<void> _onStyleLoaded() async {
    setState(() => _mapReady = true);
    await _syncMarkers();
  }

  /// Redraws all markers. Runs one at a time, so quick filter or search
  /// changes cannot leave markers from an older result on the map.
  Future<void> _syncMarkers() async {
    _syncRequested = true;
    if (_syncRunning) return;
    _syncRunning = true;
    try {
      while (_syncRequested && mounted) {
        _syncRequested = false;
        await _drawMarkers();
      }
    } finally {
      _syncRunning = false;
    }
  }

  Future<void> _drawMarkers() async {
    final controller = _mapController;
    if (controller == null || !_mapReady) return;

    // Forget the markers first, so nothing updates one that is being removed.
    _circleToPlace.clear();
    _placeIdToCircle.clear();
    _highlightedId = null;
    await controller.clearCircles();

    final places = _filteredPlaces;
    if (places.isEmpty) return;
    final circles = await controller.addCircles([
      for (final place in places) _markerOptions(place, false),
    ]);
    for (int i = 0; i < circles.length; i++) {
      _circleToPlace[circles[i].id] = places[i];
      _placeIdToCircle[places[i].id] = circles[i];
    }
    if (!_syncRequested) await _highlightMarker(_selectedIndex);
  }

  CircleOptions _markerOptions(MapPlace place, bool isSelected) {
    return CircleOptions(
      geometry: place.position,
      circleRadius: isSelected ? 12.5 : (place.isHotel ? 7.5 : 9.0),
      circleColor: isSelected
          ? '#E53935'
          : (place.isHotel ? '#3B82F6' : '#FF5E36'),
      circleStrokeWidth: isSelected ? 3.5 : 2.5,
      circleStrokeColor: '#FFFFFF',
      circleOpacity: 0.96,
    );
  }

  Future<void> _highlightMarker(int index) async {
    final controller = _mapController;
    final places = _filteredPlaces;
    if (controller == null || !_mapReady || index >= places.length) return;
    final previousId = _highlightedId;
    final place = places[index];
    if (previousId == place.id || _placeIdToCircle[place.id] == null) return;
    _highlightedId = place.id;

    final previous = _placeIdToCircle[previousId];
    final previousPlace = _circleToPlace[previous?.id];
    if (previous != null && previousPlace != null) {
      await controller.updateCircle(
        previous,
        _markerOptions(previousPlace, false),
      );
    }
    // Skip if the markers were redrawn or another one was selected meanwhile.
    final circle = _placeIdToCircle[place.id];
    if (circle == null || _highlightedId != place.id) return;
    await controller.updateCircle(circle, _markerOptions(place, true));
  }

  void _onSearchChanged() {
    setState(() => _selectedIndex = 0);
    if (_cardPageCtrl.hasClients) _cardPageCtrl.jumpToPage(0);
    _syncMarkers();
  }

  void _onCircleTapped(Circle circle) {
    final place = _circleToPlace[circle.id];
    if (place == null) return;
    final idx = _filteredPlaces.indexWhere((p) => p.id == place.id);
    if (idx == -1) return;
    setState(() => _selectedIndex = idx);
    _highlightMarker(idx);
    _focusOnPlace(place);
    if (_cardPageCtrl.hasClients) {
      // Jump: animating would visit every card, and map stop, in between.
      _cardPageCtrl.jumpToPage(idx);
    }
  }

  Future<void> _focusOnPlace(MapPlace place) async {
    final controller = _mapController;
    if (controller == null) return;
    final targetZoom = MapPlace.kmFromCenter(place.position) > 50
        ? 10.0
        : place.isHotel
            ? 15.5
            : 13.4;
    _currentZoom = targetZoom;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(place.position, targetZoom),
      duration: const Duration(milliseconds: 550),
    );
  }

  Future<void> _zoomBy(double delta) async {
    final controller = _mapController;
    if (controller == null) return;
    _currentZoom = (_currentZoom + delta).clamp(4.0, 18.0);
    await controller.animateCamera(
      CameraUpdate.zoomTo(_currentZoom),
      duration: const Duration(milliseconds: 220),
    );
  }

  Future<void> _recenterVizag() async {
    final controller = _mapController;
    if (controller == null) return;
    _currentZoom = 12.2;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(MapPlace.cityCenter, _currentZoom),
      duration: const Duration(milliseconds: 500),
    );
  }

  void _applyFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
      _selectedIndex = 0;
    });
    _syncMarkers();
    final places = _filteredPlaces;
    if (places.isNotEmpty) {
      if (_cardPageCtrl.hasClients) {
        _cardPageCtrl.jumpToPage(0);
      }
      if (filter == MapPlace.hotelCategory) {
        _recenterVizag(); // Show the hotels across the city.
      } else {
        _focusOnPlace(places.first);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppTypography.notification(color: Colors.white)),
        backgroundColor: AppTheme.darkNavy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        // Sits above the place cards, so they can still be tapped.
        margin: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).padding.bottom + 170,
        ),
        duration: const Duration(milliseconds: 1700),
      ),
    );
  }

  Future<void> _openPlaceOptions(MapPlace place) async {
    if (place.isGuide) {
      await openPlaceGuide(
        context,
        title: place.name,
        showMessage: _showSnack,
      );
      return;
    }
    if (place.isHotel) {
      if (place.hasHotelDetails) {
        await showPlaceDetailsSheet(context, place);
      } else {
        await _focusOnPlace(place);
      }
      return;
    }
    final price = place.adultPrice!;
    final added = await Navigator.of(context).push<TripCartItem>(
      MaterialPageRoute(
        builder: (_) => TravellerPlaceOptionsScreen(
          title: place.name,
          categorySubtitle: '${place.category} • ${place.city}',
          imagePath: place.cover,
          adultPrice: price,
          childPrice: place.childPrice ?? price,
          duration: place.duration,
          rating: place.rating,
          description: place.description.isEmpty ? null : place.description,
        ),
      ),
    );
    if (added != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Added ${added.title} (${added.dateLabel}) to Cart!',
            style: AppTypography.notification(color: Colors.white),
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
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    // The cards grow with the phone's text size, so nothing is cut off.
    final textScale = MediaQuery.textScalerOf(context).scale(100) / 100;
    final cardHeight = 138 + 84 * (textScale - 1).clamp(0.0, 2.0);
    final places = _filteredPlaces;
    final filters = _content.filters;

    return Scaffold(
      backgroundColor: const Color(0xFFFAEEE2),
      body: Stack(
        children: [
          // 1. FULL-SCREEN MAPLIBRE + OPENSTREETMAP VIEW
          MapLibreMap(
            styleString: _osmStyleUrl,
            initialCameraPosition: const CameraPosition(
              target: MapPlace.cityCenter,
              zoom: 12.2,
            ),
            onMapCreated: _onMapCreated,
            onStyleLoadedCallback: _onStyleLoaded,
            compassEnabled: true,
            rotateGesturesEnabled: true,
            tiltGesturesEnabled: true,
            zoomGesturesEnabled: true,
            scrollGesturesEnabled: true,
            myLocationEnabled: false,
            attributionButtonPosition: AttributionButtonPosition.topLeft,
            attributionButtonMargins: Point(16, topPad + 116),
          ),

          // Loading indicator until tiles style initializes
          if (!_mapReady)
            Container(
              color: const Color(0xFFFAEEE2).withValues(alpha: 0.72),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppTheme.primaryOrange),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Loading OpenStreetMap...',
                      style: AppTypography.notification(color: AppTheme.darkNavy),
                    ),
                  ],
                ),
              ),
            ),

          // 2. TOP SEARCH BAR & CATEGORY FILTER CHIPS
          Positioned(
            top: topPad + 10,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBF7),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.softBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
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
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBF7),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppTheme.softBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: AppTheme.primaryOrange,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: (_) => _onSearchChanged(),
                                style: AppTypography.input(color: AppTheme.darkNavy),
                                decoration: InputDecoration(
                                  hintText: 'Explore Vizag places on map...',
                                  hintStyle: AppTypography.input(
                                    color: AppTheme.slateText,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            if (_searchCtrl.text.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  _searchCtrl.clear();
                                  _onSearchChanged();
                                },
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppTheme.slateText,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final f = filters[i];
                      final selected = _selectedFilter == f;
                      return GestureDetector(
                        onTap: () => _applyFilter(f),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: selected ? AppTheme.primaryGradient : null,
                            color: selected ? null : const Color(0xFFFFFBF7),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? Colors.transparent
                                  : AppTheme.softBorder,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.10),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            f,
                            style: AppTypography.label(
                              color:
                                  selected ? Colors.white : AppTheme.darkNavy,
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

          // 3. RIGHT-SIDE MAP CONTROLS (ZOOM + / - & RECENTER)
          Positioned(
            right: 16,
            bottom: bottomPad + cardHeight + 30,
            child: Column(
              children: [
                _mapControlBtn(Icons.add_rounded, () => _zoomBy(1.0)),
                const SizedBox(height: 8),
                _mapControlBtn(Icons.remove_rounded, () => _zoomBy(-1.0)),
                const SizedBox(height: 10),
                _mapControlBtn(
                  Icons.my_location_rounded,
                  _recenterVizag,
                  accent: true,
                ),
              ],
            ),
          ),

          // 4. BOTTOM INTERACTIVE PLACE CAROUSEL
          if (places.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPad + 14,
              child: SizedBox(
                height: cardHeight,
                child: PageView.builder(
                  controller: _cardPageCtrl,
                  physics: const BouncingScrollPhysics(),
                  itemCount: places.length,
                  onPageChanged: (index) {
                    // Read the list again: the filter may have just changed.
                    final current = _filteredPlaces;
                    if (index >= current.length) return;
                    setState(() => _selectedIndex = index);
                    _highlightMarker(index);
                    _focusOnPlace(current[index]);
                  },
                  itemBuilder: (context, index) {
                    final place = places[index];
                    final isActive = index == _selectedIndex;
                    return _buildPlaceCard(place, isActive);
                  },
                ),
              ),
            )
          else
            Positioned(
              left: 20,
              right: 20,
              bottom: bottomPad + 24,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBF7),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.softBorder),
                ),
                child: Text(
                  _searchCtrl.text.isEmpty
                      ? 'There is nothing here yet.'
                      : 'No places match "${_searchCtrl.text}". Try another search or select All.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body(color: AppTheme.slateText),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _mapControlBtn(
    IconData icon,
    VoidCallback onTap, {
    bool accent = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: accent ? AppTheme.primaryOrange : const Color(0xFFFFFBF7),
          shape: BoxShape.circle,
          border: accent ? null : Border.all(color: AppTheme.softBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: accent ? Colors.white : AppTheme.darkNavy,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildPlaceCard(MapPlace place, bool isActive) {
    return GestureDetector(
      onTap: () => _openPlaceOptions(place),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: EdgeInsets.symmetric(
          horizontal: 6,
          vertical: isActive ? 0 : 6,
        ),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppTheme.primaryOrange : AppTheme.softBorder,
            width: isActive ? 1.6 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image + Heart
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: place.isHotel && place.images.isEmpty
                      ? Container(
                          width: 102,
                          color: const Color(0xFFE8F0FE),
                          child: const Icon(
                            Icons.apartment_rounded,
                            size: 40,
                            color: Color(0xFF3B82F6),
                          ),
                        )
                      : AppImage(
                          place.cover,
                          width: 102,
                          height: double.infinity,
                        ),
                ),
                if (!place.isHotel)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: ValueListenableBuilder<List<WishlistDestination>>(
                      valueListenable: WishlistStore.instance.itemsNotifier,
                      builder: (_, __, ___) {
                        final saved = WishlistStore.instance.contains(place.name);
                        return GestureDetector(
                          onTap: () {
                            final added = WishlistStore.instance.toggle(
                              place.isGuide
                                  ? WishlistDestination.guide(
                                      title: place.name,
                                      subtitle:
                                          '${place.category} • ${place.city}',
                                      imagePath: place.cover,
                                    )
                                  : WishlistDestination(
                                      title: place.name,
                                      subtitle:
                                          '${place.category} • ${place.city}',
                                      imagePath: place.cover,
                                      adultPrice: place.adultPrice!,
                                      childPrice: place.childPrice ??
                                          place.adultPrice!,
                                      duration: place.duration,
                                      rating: place.rating,
                                    ),
                            );
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  added
                                      ? 'Saved ${place.name} to Wishlist!'
                                      : 'Removed from Wishlist',
                                  style: AppTypography.notification(color: Colors.white),
                                ),
                                backgroundColor: AppTheme.darkNavy,
                                duration: const Duration(milliseconds: 1100),
                              ),
                            );
                          },
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              saved
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 14,
                              color: saved
                                  ? AppTheme.primaryRed
                                  : AppTheme.darkNavy,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle(color: AppTheme.darkNavy),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    place.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption(color: AppTheme.slateText),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (place.rating.isNotEmpty) ...[
                        const Icon(Icons.star_rounded,
                            size: 14, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            place.rating,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                AppTypography.label(color: AppTheme.darkNavy),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      const Icon(Icons.near_me_rounded,
                          size: 12, color: AppTheme.primaryOrange),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          place.distance,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.label(color: AppTheme.slateText),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Shrinks to fit, so the button always has room.
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              place.isHotel
                                  ? (place.pricePerNight == null
                                      ? 'Hotel'
                                      : '${rupees(place.pricePerNight!)} / night')
                                  : place.isGuide
                                      ? 'Travel guide'
                                      : 'From ${rupees(place.adultPrice!)}',
                              maxLines: 1,
                              style: AppTypography.price(
                                  color: AppTheme.primaryOrange),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          place.isHotel && !place.hasHotelDetails
                              ? 'Locate'
                              : 'View →',
                          maxLines: 1,
                          style: AppTypography.buttonSmall(color: Colors.white),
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
