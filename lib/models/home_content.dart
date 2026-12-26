/// A price with Indian digit grouping, e.g. ₹1,49,999.
String rupees(int amount) {
  final digits = '$amount';
  if (digits.length <= 3) return '₹$digits';
  final split = digits.length - 3;
  final head = digits
      .substring(0, split)
      .replaceAllMapped(RegExp(r'\B(?=(\d\d)+$)'), (_) => ',');
  return '₹$head,${digits.substring(split)}';
}

/// A category, banner or card on the Home screen.
class HomeItem {
  final String title;
  final String subtitle;

  /// Small tag above the title of a banner.
  final String badge;

  /// Line under the title when the item is opened, e.g. "Nature • Araku".
  final String caption;
  final String slogan;
  final String distance;
  final String rating;
  final String duration;

  /// Without an adult price the item cannot be booked.
  final int? adultPrice;
  final int? childPrice;
  final List<String> tags;

  /// A web address, or the path of an image bundled with the app.
  final String image;
  final DateTime? endsAt;

  // Categories only.
  final String icon;

  /// Hex colour of the icon, e.g. #FF5E36.
  final String color;

  /// What a tap opens: `explore`, `hotels`, `plan_trip`, `coming_soon`, or
  /// `tag:` and the ID of a map tag.
  final String link;

  const HomeItem({
    required this.title,
    this.image = '',
    this.subtitle = '',
    this.badge = '',
    this.caption = '',
    this.slogan = '',
    this.distance = '',
    this.rating = '',
    this.duration = '',
    this.adultPrice,
    this.childPrice,
    this.tags = const [],
    this.endsAt,
    this.icon = '',
    this.color = '',
    this.link = '',
  });

  factory HomeItem.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key] as String? ?? '';
    return HomeItem(
      title: json['title'] as String,
      image: json['image_url'] as String,
      subtitle: text('subtitle'),
      badge: text('badge_text'),
      caption: text('caption'),
      slogan: text('slogan'),
      distance: text('distance_label'),
      rating: text('rating_label'),
      duration: text('duration_label'),
      adultPrice: json['adult_price'] as int?,
      childPrice: json['child_price'] as int?,
      tags: [...(json['tags'] as List? ?? const []).cast<String>()],
      endsAt: DateTime.tryParse(text('ends_at')),
      icon: text('icon'),
      color: text('color'),
      link: text('link'),
    );
  }

  /// The title on one line. Banners may break it over two.
  String get name => title.replaceAll('\n', ' ');
  String get details => caption.isEmpty ? subtitle : caption;
  bool get isBookable => adultPrice != null;

  String get priceLabel => rupees(adultPrice ?? 0);
}

class HomeSection {
  final String title;
  final bool isVisible;
  final List<HomeItem> items;

  const HomeSection(this.title, this.items, {this.isVisible = true});

  factory HomeSection.fromJson(Map<String, dynamic> json) => HomeSection(
        json['title'] as String,
        [
          for (final item in json['items'] as List)
            HomeItem.fromJson(item as Map<String, dynamic>),
        ],
        isVisible: json['is_visible'] as bool,
      );
}

/// What the Home screen shows. The admin panel manages it under App Content.
class HomeContent {
  final Map<String, HomeSection> _sections;

  const HomeContent(this._sections);

  /// Reads the rows of `app_content_sections`, each with its `items`.
  factory HomeContent.fromJson(List<dynamic> rows) => HomeContent({
        for (final row in rows.cast<Map<String, dynamic>>())
          row['key'] as String: HomeSection.fromJson(row),
      });

  bool get isEmpty => _sections.isEmpty;

  String title(String key) => _sections[key]?.title ?? '';

  /// Empty when the section is hidden. Items that ended since the last refresh
  /// are left out, so an old offer is not shown offline.
  List<HomeItem> items(String key) {
    final section = _sections[key];
    if (section == null || !section.isVisible) return const [];
    final now = DateTime.now();
    return [
      for (final item in section.items)
        if (item.endsAt == null || item.endsAt!.isAfter(now)) item,
    ];
  }

  /// Shown until the app has loaded content for the first time.
  static const bundled = HomeContent({
    'category': HomeSection('Categories', [
      HomeItem(
        title: 'Explore',
        icon: 'explore',
        color: '#FF5E36',
        link: 'explore',
      ),
      HomeItem(
        title: 'Hotels',
        icon: 'hotel',
        color: '#3B82F6',
        link: 'hotels',
      ),
      HomeItem(
        title: 'My Plans',
        icon: 'calendar',
        color: '#EC4899',
        link: 'my_plans',
      ),
      HomeItem(
        title: 'Transport',
        icon: 'bus',
        color: '#10B981',
        link: 'coming_soon',
      ),
      HomeItem(
        title: 'Car Rentals',
        icon: 'key',
        color: '#8B5CF6',
        link: 'coming_soon',
      ),
      HomeItem(
        title: 'All',
        icon: 'grid',
        color: '#F59E0B',
        link: 'explore',
      ),
    ]),
    'hero_banner': HomeSection('Featured banners', [
      HomeItem(
        badge: 'ADVENTURE & WATER SPORTS',
        title: 'Rushikonda\nBlue Flag Beach',
        subtitle: 'Surfing, Water Sports & Scenic Views',
        caption: 'Adventure & Water Sports • Visakhapatnam',
        distance: '6.2 km',
        rating: '4.8 (2.4K)',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
        image: 'assets/images/booking_rushikonda.png',
        slogan: 'Where the Ocean\nMeets Adventure',
      ),
      HomeItem(
        badge: 'NATURE & HILL RESORT',
        title: 'Araku Valley &\nCoffee Hills',
        subtitle: 'Waterfalls, Plantations & Borra Caves',
        caption: 'Nature & Hill Resort • Visakhapatnam',
        distance: '114 km',
        rating: '4.9 (3.8K)',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
        image: 'assets/images/booking_araku_hq.png',
        slogan: 'Serenity in the\nEastern Ghats',
      ),
      HomeItem(
        badge: 'SCENIC PANORAMA',
        title: 'Kailasagiri\nHilltop Park',
        subtitle: 'Panoramic Coastal Views & Ropeway',
        caption: 'Scenic Panorama • Visakhapatnam',
        distance: '8.5 km',
        rating: '4.7 (1.9K)',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
        image: 'assets/images/booking_kailasagiri.png',
        slogan: 'Above the Clouds\nOverlooking Sea',
      ),
      HomeItem(
        badge: 'GOLDEN COAST RETREAT',
        title: 'Yarada Beach &\nCliff Coast',
        subtitle: 'Golden Sands Surrounded by Green Hills',
        caption: 'Golden Coast Retreat • Visakhapatnam',
        distance: '15.0 km',
        rating: '4.8 (2.1K)',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
        image: 'assets/images/booking_yarada.png',
        slogan: 'Untouched Beauty\nOf Vizag Coast',
      ),
      HomeItem(
        badge: 'HERITAGE & CLIFFS',
        title: "Dolphin's Nose\n& Lighthouse",
        subtitle: 'Historic Promontory & Coastal Views',
        caption: 'Heritage & Cliffs • Visakhapatnam',
        distance: '12.3 km',
        rating: '4.6 (1.5K)',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
        image: 'assets/images/booking_dolphins_nose.png',
        slogan: 'Historic Beacon\nBy the Ocean',
      ),
    ]),
    'featured_experience': HomeSection('Featured Experiences', [
      HomeItem(
        title: 'Visakhapatnam Getaway',
        subtitle: '3 Days • Beach • Food • Culture',
        caption: 'Beaches & Culture • Visakhapatnam',
        rating: '4.8 (2.1K)',
        duration: '3 Days',
        adultPrice: 6999,
        childPrice: 4499,
        image: 'assets/images/booking_rk_beach.png',
      ),
      HomeItem(
        title: 'Araku Valley Escape',
        subtitle: '2 Days • Nature • Waterfalls • Hills',
        caption: 'Nature & Hills • Visakhapatnam',
        rating: '4.8 (2.1K)',
        duration: '2 Days',
        adultPrice: 4999,
        childPrice: 2999,
        image: 'assets/images/booking_araku_hq.png',
      ),
    ]),
    'destination': HomeSection('Trending Destinations', [
      HomeItem(
        title: 'Rushikonda',
        subtitle: 'Beach & Water Sports',
        caption: 'Beach & Water Sports • Visakhapatnam',
        rating: '4.8 (2.1K)',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
        image: 'assets/images/booking_rushikonda.png',
      ),
      HomeItem(
        title: 'Araku Valley',
        subtitle: 'Hills & Nature',
        caption: 'Hills & Nature • Visakhapatnam',
        rating: '4.8 (2.1K)',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
        image: 'assets/images/booking_araku_hq.png',
      ),
      HomeItem(
        title: 'Kailasagiri',
        subtitle: 'View Point',
        caption: 'View Point • Visakhapatnam',
        rating: '4.8 (2.1K)',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
        image: 'assets/images/booking_kailasagiri.png',
      ),
      HomeItem(
        title: 'Yarada Beach',
        subtitle: 'Beach & Adventure',
        caption: 'Beach & Adventure • Visakhapatnam',
        rating: '4.8 (2.1K)',
        duration: '2 – 3 hours',
        adultPrice: 499,
        childPrice: 299,
        image: 'assets/images/booking_yarada.png',
      ),
    ]),
    'recommendation': HomeSection('AI Recommends For You', [
      HomeItem(
        title: '7-Day Vizag & Araku Explorer',
        subtitle:
            'Perfect balance of adventure, relaxation and local experiences.',
        caption: 'Heritage & Hills • Visakhapatnam',
        rating: '4.8 (2.1K)',
        duration: '7 Days',
        adultPrice: 14999,
        childPrice: 9999,
        tags: ['Beaches', 'Hills', 'Culture', 'Nature'],
        image: 'assets/images/booking_simhachalam.png',
      ),
    ]),
    'plan_trip_banner': HomeSection('Plan My Trip', [
      HomeItem(
        badge: 'CUSTOM ITINERARY',
        title: 'Design Your Dream Trip',
        subtitle: 'Choose destinations, dates & categories in seconds.',
        image: 'assets/images/booking_rushikonda.png',
      ),
    ]),
  });
}
