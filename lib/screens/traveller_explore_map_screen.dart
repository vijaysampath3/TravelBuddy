import 'dart:math';
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../models/trip_cart_item.dart';
import '../models/vizag_hotels.dart';
import '../models/vizag_reels.dart';
import '../models/wishlist_store.dart';
import '../theme/app_theme.dart';
import '../widgets/reel_details_sheet.dart';
import 'traveller_place_options_screen.dart';

class _MapPlace {
  final String id;
  final String name;
  final String category;
  final String subtitle;
  final String imagePath;
  final LatLng position;
  final String rating;
  final String distance;
  final String duration;
  final int adultPrice;
  final int childPrice;

  const _MapPlace({
    required this.id,
    required this.name,
    required this.category,
    required this.subtitle,
    required this.imagePath,
    required this.position,
    required this.rating,
    required this.distance,
    required this.duration,
    required this.adultPrice,
    required this.childPrice,
  });

  /// A place we have a reel for but sell no tickets to, so it has no rating or
  /// price. [name] must match the reel's title.
  const _MapPlace.guide({
    required this.id,
    required this.name,
    required this.category,
    required this.subtitle,
    required this.imagePath,
    required this.position,
    required this.distance,
  })  : rating = '',
        duration = '',
        adultPrice = 0,
        childPrice = 0;

  /// Hotels have no photo, rating or price data, so those are left empty.
  _MapPlace.hotel(VizagHotel hotel, {required this.distance})
      : id = hotel.id,
        name = hotel.name,
        category = hotelCategory,
        subtitle =
            hotel.street.isEmpty ? 'Hotel • Visakhapatnam' : hotel.street,
        imagePath = '',
        position = hotel.position,
        rating = '',
        duration = '',
        adultPrice = 0,
        childPrice = 0;

  static const String hotelCategory = 'Hotels';

  bool get isHotel => category == hotelCategory;
  bool get isGuide => !isHotel && adultPrice == 0;
}

class TravellerExploreMapScreen extends StatefulWidget {
  /// The filter chip selected when the map opens, e.g. 'Hotels'.
  final String initialFilter;

  const TravellerExploreMapScreen({super.key, this.initialFilter = 'All'});

  @override
  State<TravellerExploreMapScreen> createState() =>
      _TravellerExploreMapScreenState();
}

class _TravellerExploreMapScreenState extends State<TravellerExploreMapScreen> {
  static const LatLng _vizagCenter = LatLng(17.7231, 83.3185);

  /// Free, API-key-less OpenStreetMap vector tile style hosted by OpenFreeMap
  /// (avoids OSM volunteer tile server 403 blocks on mobile apps).
  static const String _osmStyleUrl =
      'https://tiles.openfreemap.org/styles/liberty';

  final TextEditingController _searchCtrl = TextEditingController();
  final PageController _cardPageCtrl = PageController(viewportFraction: 0.86);

  MapLibreMapController? _mapController;
  final Map<String, _MapPlace> _circleToPlace = {};
  final Map<String, Circle> _placeIdToCircle = {};

  late String _selectedFilter = widget.initialFilter;
  String? _highlightedId;
  bool _syncRunning = false;
  bool _syncRequested = false;
  int _selectedIndex = 0;
  bool _mapReady = false;
  double _currentZoom = 12.2;

  final List<String> _filters = const [
    'All',
    _MapPlace.hotelCategory,
    'Beaches',
    'Viewpoints',
    'Heritage',
    'Nature',
  ];

  final List<_MapPlace> _allPlaces = const [
    _MapPlace(
      id: 'rushikonda',
      name: 'Rushikonda Beach',
      category: 'Beaches',
      subtitle: 'Blue Flag Beach • Water Sports',
      imagePath: 'assets/images/booking_rushikonda.png',
      position: LatLng(17.7825, 83.3851),
      rating: '4.8 (2.4K)',
      distance: '12 km',
      duration: '2 – 3 hours',
      adultPrice: 499,
      childPrice: 299,
    ),
    _MapPlace(
      id: 'rk_beach',
      name: 'RK Beach Experience',
      category: 'Beaches',
      subtitle: 'Promenade • Street Food • Sunset',
      imagePath: 'assets/images/booking_rk_beach.png',
      position: LatLng(17.7143, 83.3236),
      rating: '4.7 (3.9K)',
      distance: '3.2 km',
      duration: '2 – 3 hours',
      adultPrice: 399,
      childPrice: 249,
    ),
    _MapPlace(
      id: 'kailasagiri',
      name: 'Kailasagiri Hill Park',
      category: 'Viewpoints',
      subtitle: 'Ropeway • 360° Coastal View',
      imagePath: 'assets/images/booking_kailasagiri.png',
      position: LatLng(17.7492, 83.3422),
      rating: '4.7 (1.9K)',
      distance: '8.5 km',
      duration: '2 hours',
      adultPrice: 299,
      childPrice: 199,
    ),
    _MapPlace(
      id: 'submarine',
      name: 'INS Kursura Museum',
      category: 'Heritage',
      subtitle: 'Decommissioned Submarine • RK Beach',
      imagePath: 'assets/images/booking_submarine.png',
      position: LatLng(17.7176, 83.3301),
      rating: '4.6 (1.8K)',
      distance: '4.1 km',
      duration: '1.5 hours',
      adultPrice: 249,
      childPrice: 149,
    ),
    _MapPlace(
      id: 'yarada',
      name: 'Yarada Beach',
      category: 'Beaches',
      subtitle: 'Golden Sands • Hidden Cove',
      imagePath: 'assets/images/booking_yarada.png',
      position: LatLng(17.6527, 83.2633),
      rating: '4.8 (2.1K)',
      distance: '15 km',
      duration: '3 hours',
      adultPrice: 699,
      childPrice: 399,
    ),
    _MapPlace(
      id: 'dolphins_nose',
      name: "Dolphin's Nose & Lighthouse",
      category: 'Viewpoints',
      subtitle: 'Cliffside Beacon • Harbor View',
      imagePath: 'assets/images/booking_dolphins_nose.png',
      position: LatLng(17.6766, 83.2939),
      rating: '4.6 (1.5K)',
      distance: '12.3 km',
      duration: '2 hours',
      adultPrice: 250,
      childPrice: 150,
    ),
    _MapPlace(
      id: 'simhachalam',
      name: 'Simhachalam Temple',
      category: 'Heritage',
      subtitle: '11th Century Kalinga Architecture',
      imagePath: 'assets/images/booking_simhachalam.png',
      position: LatLng(17.7664, 83.2505),
      rating: '4.9 (4.2K)',
      distance: '16 km',
      duration: '2.5 hours',
      adultPrice: 349,
      childPrice: 199,
    ),
    _MapPlace.guide(
      id: 'lumbini_park',
      name: 'Lumbini Park',
      category: 'Nature',
      subtitle: 'Buddha Statue • Seaside Gardens',
      imagePath: 'assets/images/reel_lumbini_park.jpg',
      position: LatLng(17.7412, 83.3442),
      distance: '3.4 km',
    ),
    _MapPlace.guide(
      id: 'thotlakonda',
      name: 'Thotlakonda Beach',
      category: 'Beaches',
      subtitle: 'Hilltop Views • Natural Arch',
      imagePath: 'assets/images/reel_thotlakonda.jpg',
      position: LatLng(17.8261, 83.4160),
      distance: '15 km',
    ),
    _MapPlace(
      id: 'araku',
      name: 'Araku Valley & Coffee Hills',
      category: 'Nature',
      subtitle: 'Waterfalls • Borra Caves • Misty Hills',
      imagePath: 'assets/images/booking_araku_hq.png',
      position: LatLng(18.3273, 82.8775),
      rating: '4.9 (3.8K)',
      distance: '114 km',
      duration: 'Full Day',
      adultPrice: 1299,
      childPrice: 899,
    ),
  ];

  static final List<_MapPlace> _hotels = [
    for (final hotel in vizagHotels)
      _MapPlace.hotel(hotel, distance: _distanceFromCenter(hotel.position)),
  ];

  static String _distanceFromCenter(LatLng p) {
    const degToRad = pi / 180;
    final dLat = (p.latitude - _vizagCenter.latitude) * degToRad;
    final dLng = (p.longitude - _vizagCenter.longitude) * degToRad;
    final a = pow(sin(dLat / 2), 2) +
        cos(_vizagCenter.latitude * degToRad) *
            cos(p.latitude * degToRad) *
            pow(sin(dLng / 2), 2);
    final km = 2 * 6371 * asin(sqrt(a));
    return '${km.toStringAsFixed(1)} km from centre';
  }

  List<_MapPlace> get _filteredPlaces {
    final query = _searchCtrl.text.trim().toLowerCase();
    return [..._allPlaces, ..._hotels].where((place) {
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

  CircleOptions _markerOptions(_MapPlace place, bool isSelected) {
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

  Future<void> _focusOnPlace(_MapPlace place) async {
    final controller = _mapController;
    if (controller == null) return;
    final targetZoom = place.id == 'araku'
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
      CameraUpdate.newLatLngZoom(_vizagCenter, _currentZoom),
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
      if (filter == _MapPlace.hotelCategory) {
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
        content: Text(message, style: AppTheme.sans(color: Colors.white)),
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

  Future<void> _openGuide(_MapPlace place) async {
    final reel = vizagReels.where((r) => r.title == place.name).firstOrNull;
    if (reel == null) return;
    await showReelDetailsSheet(
      context,
      destination: reel,
      onToggleTrip: () {
        reel.addedToTrip = !reel.addedToTrip;
        _showSnack(
          reel.addedToTrip
              ? 'Added ${reel.title} to your Vizag Trip'
              : 'Removed from Trip',
        );
      },
    );
  }

  Future<void> _openPlaceOptions(_MapPlace place) async {
    if (place.isGuide) {
      await _openGuide(place);
      return;
    }
    if (place.isHotel) {
      // The options screen sells timed activity tickets, not rooms.
      await _focusOnPlace(place);
      return;
    }
    final added = await Navigator.of(context).push<TripCartItem>(
      MaterialPageRoute(
        builder: (_) => TravellerPlaceOptionsScreen(
          title: place.name,
          categorySubtitle: '${place.category} • Visakhapatnam',
          imagePath: place.imagePath,
          adultPrice: place.adultPrice,
          childPrice: place.childPrice,
          duration: place.duration,
          rating: place.rating,
        ),
      ),
    );
    if (added != null && mounted) {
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
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final places = _filteredPlaces;

    return Scaffold(
      backgroundColor: const Color(0xFFFAEEE2),
      body: Stack(
        children: [
          // 1. FULL-SCREEN MAPLIBRE + OPENSTREETMAP VIEW
          MapLibreMap(
            styleString: _osmStyleUrl,
            initialCameraPosition: const CameraPosition(
              target: _vizagCenter,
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
                      style: AppTheme.sans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkNavy,
                      ),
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
                                style: AppTheme.sans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.darkNavy,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Explore Vizag places on map...',
                                  hintStyle: AppTheme.sans(
                                    fontSize: 12.5,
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
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final f = _filters[i];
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
                            style: AppTheme.sans(
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.w600,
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
            bottom: bottomPad + 168,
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
                height: 138,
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
                  'No places match "${_searchCtrl.text}". Try another search or select All.',
                  textAlign: TextAlign.center,
                  style: AppTheme.sans(
                    fontSize: 13,
                    color: AppTheme.slateText,
                  ),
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

  Widget _buildPlaceCard(_MapPlace place, bool isActive) {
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
                  child: place.isHotel
                      ? Container(
                          width: 102,
                          color: const Color(0xFFE8F0FE),
                          child: const Icon(
                            Icons.apartment_rounded,
                            size: 40,
                            color: Color(0xFF3B82F6),
                          ),
                        )
                      : Image.asset(
                        place.imagePath,
                        width: 102,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 102,
                          color: AppTheme.iconBoxBg,
                        ),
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
                                  ? WishlistDestination(
                                      title: place.name,
                                      subtitle:
                                          '${place.category} • Visakhapatnam',
                                      imagePath: place.imagePath,
                                    )
                                  : WishlistDestination(
                                title: place.name,
                                subtitle: '${place.category} • Visakhapatnam',
                                imagePath: place.imagePath,
                                adultPrice: place.adultPrice,
                                childPrice: place.childPrice,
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
                                  style: AppTheme.sans(color: Colors.white),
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
                    style: AppTheme.serif(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    place.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.sans(
                      fontSize: 11,
                      color: AppTheme.slateText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (place.rating.isNotEmpty) ...[
                        const Icon(Icons.star_rounded,
                            size: 14, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 2),
                        Text(
                          place.rating,
                          style: AppTheme.sans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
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
                          style: AppTheme.sans(
                            fontSize: 10.5,
                            color: AppTheme.slateText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        place.isHotel
                            ? 'Hotel'
                            : place.isGuide
                                ? 'Travel guide'
                                : 'From ₹${place.adultPrice}',
                        style: AppTheme.sans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          place.isHotel ? 'Locate' : 'View →',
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
  }
}
