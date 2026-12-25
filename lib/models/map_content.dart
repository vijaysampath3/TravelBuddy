import 'dart:math';

import 'package:maplibre_gl/maplibre_gl.dart';

import 'vizag_hotels.dart';

/// A place or hotel on the Explore map.
class MapPlace {
  static const String hotelCategory = 'Hotels';

  final String id;
  final String name;

  /// The tag the place is filtered by, or [hotelCategory].
  final String category;
  final String city;

  /// A short line under the name. For a hotel, its address.
  final String subtitle;
  final String description;

  /// Web addresses or bundled asset paths. The first is the cover.
  final List<String> images;
  final LatLng position;
  final String rating;
  final String distance;
  final String duration;
  final String bestSeason;

  /// Without an adult price the place is a guide: nothing can be booked.
  final int? adultPrice;
  final int? childPrice;

  // Hotels only.
  final String phone;
  final String website;
  final int? pricePerNight;
  final List<String> amenities;

  const MapPlace({
    required this.id,
    required this.name,
    required this.category,
    required this.position,
    required this.distance,
    this.city = 'Visakhapatnam',
    this.subtitle = '',
    this.description = '',
    this.images = const [],
    this.rating = '',
    this.duration = '',
    this.bestSeason = '',
    this.adultPrice,
    this.childPrice,
    this.phone = '',
    this.website = '',
    this.pricePerNight,
    this.amenities = const [],
  });

  factory MapPlace.fromJson(
    Map<String, dynamic> json, {
    required String imageBase,
    bool hotel = false,
  }) {
    String text(String key) => json[key] as String? ?? '';
    List<String> list(String key) =>
        [...(json[key] as List? ?? const []).cast<String>()];
    String either(String first, String second) =>
        first.isEmpty ? second : first;
    final position = LatLng(
      (json['latitude'] as num).toDouble(),
      (json['longitude'] as num).toDouble(),
    );
    final city = text('city');
    return MapPlace(
      id: json['id'] as String,
      name: json['name'] as String,
      category: hotel ? hotelCategory : json['category'] as String,
      city: city,
      subtitle: hotel
          ? either(text('address'), 'Hotel • $city')
          : either(text('subtitle'), city),
      description: text('description'),
      images: [for (final path in list('image_paths')) '$imageBase$path'],
      position: position,
      rating: text('rating_label'),
      distance: either(text('distance_label'), distanceFromCenter(position)),
      duration: text('duration_label'),
      bestSeason: text('best_season'),
      adultPrice: json['adult_price'] as int?,
      childPrice: json['child_price'] as int?,
      phone: text('phone'),
      website: text('website'),
      pricePerNight: json['price_per_night'] as int?,
      amenities: list('amenities'),
    );
  }

  bool get isHotel => category == hotelCategory;
  bool get isGuide => !isHotel && adultPrice == null;
  String get cover => images.firstOrNull ?? '';

  /// Whether there is more to show than a hotel's name and address.
  bool get hasHotelDetails =>
      images.isNotEmpty ||
      description.isNotEmpty ||
      phone.isNotEmpty ||
      website.isNotEmpty ||
      pricePerNight != null ||
      amenities.isNotEmpty;

  static const LatLng cityCenter = LatLng(17.7231, 83.3185);

  static double kmFromCenter(LatLng p) {
    const degToRad = pi / 180;
    final dLat = (p.latitude - cityCenter.latitude) * degToRad;
    final dLng = (p.longitude - cityCenter.longitude) * degToRad;
    final a = pow(sin(dLat / 2), 2) +
        cos(cityCenter.latitude * degToRad) *
            cos(p.latitude * degToRad) *
            pow(sin(dLng / 2), 2);
    return 2 * 6371 * asin(sqrt(a));
  }

  static String distanceFromCenter(LatLng p) =>
      '${kmFromCenter(p).toStringAsFixed(1)} km from centre';
}

class PlaceTag {
  final String id;
  final String name;
  const PlaceTag(this.id, this.name);
}

/// What the Explore map shows. The admin panel manages it under Destinations
/// and Hotels.
class MapContent {
  final List<PlaceTag> tags;
  final List<MapPlace> places;
  final List<MapPlace> hotels;

  const MapContent({
    required this.tags,
    required this.places,
    required this.hotels,
  });

  factory MapContent.fromJson({
    required List<dynamic> tags,
    required List<dynamic> places,
    required List<dynamic> hotels,
    required String imageBase,
  }) {
    final shownTags = [
      for (final tag in tags)
        PlaceTag(tag['id'] as String, tag['name'] as String),
    ];
    final names = {for (final tag in shownTags) tag.name};
    List<MapPlace> read(List<dynamic> rows, {bool hotel = false}) => [
          for (final row in rows)
            MapPlace.fromJson(
              row as Map<String, dynamic>,
              imageBase: imageBase,
              hotel: hotel,
            ),
        ];
    return MapContent(
      tags: shownTags,
      // Hiding a tag hides its places too.
      places: [
        for (final place in read(places))
          if (names.contains(place.category)) place,
      ],
      hotels: read(hotels, hotel: true)
        ..sort((a, b) => MapPlace.kmFromCenter(a.position)
            .compareTo(MapPlace.kmFromCenter(b.position))),
    );
  }

  /// The filter buttons. Ones that would show nothing are left out.
  List<String> get filters => [
        'All',
        if (hotels.isNotEmpty) MapPlace.hotelCategory,
        for (final tag in tags)
          if (places.any((place) => place.category == tag.name)) tag.name,
      ];

  String? tagName(String id) =>
      tags.where((tag) => tag.id == id).firstOrNull?.name;

  /// Shown until the app has loaded content for the first time.
  static final bundled = MapContent(
    tags: const [
      PlaceTag('beaches', 'Beaches'),
      PlaceTag('viewpoints', 'Viewpoints'),
      PlaceTag('heritage', 'Heritage'),
      PlaceTag('nature', 'Nature'),
    ],
    hotels: [
      for (final hotel in vizagHotels)
        MapPlace(
          id: hotel.id,
          name: hotel.name,
          category: MapPlace.hotelCategory,
          subtitle:
              hotel.street.isEmpty ? 'Hotel • Visakhapatnam' : hotel.street,
          position: hotel.position,
          distance: MapPlace.distanceFromCenter(hotel.position),
        ),
    ],
    places: const [
      MapPlace(
        id: 'rushikonda',
        name: 'Rushikonda Beach',
        category: 'Beaches',
        subtitle: 'Blue Flag Beach • Water Sports',
        images: ['assets/images/booking_rushikonda.png'],
        position: LatLng(17.7825, 83.3851),
        rating: '4.8 (2.4K)',
        distance: '12 km',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
      ),
      MapPlace(
        id: 'rk_beach',
        name: 'RK Beach Experience',
        category: 'Beaches',
        subtitle: 'Promenade • Street Food • Sunset',
        images: ['assets/images/booking_rk_beach.png'],
        position: LatLng(17.7143, 83.3236),
        rating: '4.7 (3.9K)',
        distance: '3.2 km',
        duration: '2 – 3 hours',
        adultPrice: 399,
        childPrice: 249,
      ),
      MapPlace(
        id: 'kailasagiri',
        name: 'Kailasagiri Hill Park',
        category: 'Viewpoints',
        subtitle: 'Ropeway • 360° Coastal View',
        images: ['assets/images/booking_kailasagiri.png'],
        position: LatLng(17.7492, 83.3422),
        rating: '4.7 (1.9K)',
        distance: '8.5 km',
        duration: '2 hours',
        adultPrice: 299,
        childPrice: 199,
      ),
      MapPlace(
        id: 'submarine',
        name: 'INS Kursura Museum',
        category: 'Heritage',
        subtitle: 'Decommissioned Submarine • RK Beach',
        images: ['assets/images/booking_submarine.png'],
        position: LatLng(17.7176, 83.3301),
        rating: '4.6 (1.8K)',
        distance: '4.1 km',
        duration: '1.5 hours',
        adultPrice: 249,
        childPrice: 149,
      ),
      MapPlace(
        id: 'yarada',
        name: 'Yarada Beach',
        category: 'Beaches',
        subtitle: 'Golden Sands • Hidden Cove',
        images: ['assets/images/booking_yarada.png'],
        position: LatLng(17.6527, 83.2633),
        rating: '4.8 (2.1K)',
        distance: '15 km',
        duration: '3 hours',
        adultPrice: 699,
        childPrice: 399,
      ),
      MapPlace(
        id: 'dolphins_nose',
        name: "Dolphin's Nose & Lighthouse",
        category: 'Viewpoints',
        subtitle: 'Cliffside Beacon • Harbor View',
        images: ['assets/images/booking_dolphins_nose.png'],
        position: LatLng(17.6766, 83.2939),
        rating: '4.6 (1.5K)',
        distance: '12.3 km',
        duration: '2 hours',
        adultPrice: 250,
        childPrice: 150,
      ),
      MapPlace(
        id: 'simhachalam',
        name: 'Simhachalam Temple',
        category: 'Heritage',
        subtitle: '13th Century Kalinga Architecture',
        images: ['assets/images/booking_simhachalam.png'],
        position: LatLng(17.7664, 83.2505),
        rating: '4.9 (4.2K)',
        distance: '16 km',
        duration: '2.5 hours',
        adultPrice: 349,
        childPrice: 199,
      ),
      MapPlace(
        id: 'lumbini_park',
        name: 'Lumbini Park',
        category: 'Nature',
        subtitle: 'Buddha Statue • Seaside Gardens',
        images: ['assets/images/reel_lumbini_park.jpg'],
        position: LatLng(17.7412, 83.3442),
        distance: '3.4 km',
      ),
      MapPlace(
        id: 'tenneti_park',
        name: 'Tenneti Park',
        category: 'Viewpoints',
        subtitle: 'Sea Views • MV Maa Ship',
        images: ['assets/images/reel_tenneti_park.jpg'],
        position: LatLng(17.7476, 83.3499),
        distance: '4.3 km',
      ),
      MapPlace(
        id: 'thotlakonda',
        name: 'Thotlakonda Beach',
        category: 'Beaches',
        subtitle: 'Hilltop Views • Natural Arch',
        images: ['assets/images/reel_thotlakonda.jpg'],
        position: LatLng(17.8261, 83.4160),
        distance: '15 km',
      ),
      MapPlace(
        id: 'araku',
        name: 'Araku Valley & Coffee Hills',
        category: 'Nature',
        subtitle: 'Waterfalls • Borra Caves • Misty Hills',
        images: ['assets/images/booking_araku_hq.png'],
        position: LatLng(18.3273, 82.8775),
        rating: '4.9 (3.8K)',
        distance: '114 km',
        duration: 'Full Day',
        adultPrice: 1299,
        childPrice: 899,
      ),
    ],
  );
}
