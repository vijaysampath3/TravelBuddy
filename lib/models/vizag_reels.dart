import 'package:flutter/material.dart';

/// A short "at a glance" fact shown in a reel's details, e.g. Entry: ₹20.
class ReelFact {
  final IconData icon;
  final String label;
  final String value;

  const ReelFact(this.icon, this.label, this.value);

  /// The icons the admin panel offers. Keep the names in step with
  /// `src/lib/factIcons.ts` in the panel.
  static const icons = <String, IconData>{
    'distance': Icons.route_rounded,
    'time': Icons.wb_twilight_rounded,
    'hours': Icons.schedule_rounded,
    'season': Icons.calendar_month_rounded,
    'ticket': Icons.confirmation_number_rounded,
    'warning': Icons.warning_amber_rounded,
    'dress': Icons.checkroom_rounded,
    'festival': Icons.celebration_rounded,
    'parking': Icons.local_parking_rounded,
    'bus': Icons.directions_bus_rounded,
    'food': Icons.restaurant_rounded,
    'camera': Icons.photo_camera_rounded,
    'info': Icons.info_rounded,
  };

  factory ReelFact.fromJson(Map<String, dynamic> json) => ReelFact(
        icons[json['icon']] ?? Icons.info_rounded,
        json['label'] as String,
        json['value'] as String,
      );
}

/// Data Model for Vizag Tourist Destinations in Reels Feed
class Destination {
  final String location;
  final String title;
  final String description;

  /// Poster shown until the video plays. A URL or a bundled asset path.
  final String imageUrl;

  /// A URL or a bundled asset path. Without one the reel is a still image.
  final String? video;
  final bool isAnimatedReel;
  final List<String> tags;
  final List<ReelFact> facts;
  final List<String> highlights;
  final List<String> tips;
  final DateTime? endsAt;
  int likes;
  bool liked;
  bool saved;
  bool addedToTrip;

  Destination({
    required this.location,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.video,
    this.isAnimatedReel = false,
    required this.tags,
    this.facts = const [],
    this.highlights = const [],
    this.tips = const [],
    this.endsAt,
    this.likes = 0,
    this.liked = false,
    this.saved = false,
    this.addedToTrip = false,
  });

  /// Reads a row of the `reels` table. Files that are also bundled with the
  /// app are played from there, which is faster and uses no data.
  factory Destination.fromJson(
    Map<String, dynamic> json, {
    required String mediaBase,
  }) {
    List<String> list(String key) =>
        [...(json[key] as List? ?? const []).cast<String>()];
    final image = json['image_path'] as String;
    final video = json['video_path'] as String?;
    final bundledImage = 'assets/images/$image';
    final bundledVideo = 'assets/videos/$video';
    return Destination(
      title: json['title'] as String,
      location: json['location'] as String,
      description: json['description'] as String,
      imageUrl: vizagReels.any((r) => r.imageUrl == bundledImage)
          ? bundledImage
          : '$mediaBase$image',
      video: video == null
          ? null
          : vizagReels.any((r) => r.video == bundledVideo)
              ? bundledVideo
              : '$mediaBase$video',
      tags: list('tags'),
      facts: [
        for (final fact in json['facts'] as List)
          ReelFact.fromJson(fact as Map<String, dynamic>),
      ],
      highlights: list('highlights'),
      tips: list('tips'),
      endsAt: DateTime.tryParse(json['ends_at'] as String? ?? ''),
    );
  }

  /// Tells whether two versions of a reel play the same thing.
  String get key => '$title|$video|$imageUrl';
  bool get hasVideoToDownload => video?.startsWith('http') ?? false;
  bool get hasDetails =>
      facts.isNotEmpty || highlights.isNotEmpty || tips.isNotEmpty;
}

/// The reels bundled with the app, shown until it has loaded the ones managed
/// in the admin panel. Likes are kept only while the app is running.
final List<Destination> vizagReels = [
  Destination(
    location: 'Bheemili Beach Road, Visakhapatnam',
    title: 'Thotlakonda Beach',
    description:
        'Where green hills meet the Bay of Bengal. Wander the garden paths of '
        'the hilltop Beach View Park, take in the sweep of the coast, then '
        'head down to a quiet, rocky shore known for its natural sea arch. An '
        'ancient Buddhist monastery shares the same hill.',
    imageUrl: 'assets/images/reel_thotlakonda.jpg',
    video: 'assets/videos/reel_thotlakonda.mp4',
    tags: [
      'Sea View',
      'Hilltop Park',
      'Natural Arch',
      'Buddhist Heritage',
      'Sunrise',
      'Photography',
    ],
    facts: const [
      ReelFact(Icons.route_rounded, 'Distance', '21 km from Vizag station'),
      ReelFact(Icons.wb_twilight_rounded, 'Best time', 'Early morning'),
      ReelFact(Icons.calendar_month_rounded, 'Season', 'October to February'),
      ReelFact(
        Icons.confirmation_number_rounded,
        'Buddhist site entry',
        'About ₹20',
      ),
    ],
    highlights: const [
      'Panoramic Bay of Bengal views from the hilltop Beach View Park',
      'Landscaped lawns, thatched gazebos and flower-lined walkways',
      'The natural rock arch on the shore, a favourite for photoshoots',
      'Remains of a Buddhist monastery that housed over 100 monks, excavated '
          'between 1988 and 1993',
    ],
    tips: const [
      'Take the 900K bus towards Bheemili, or an auto from MVP Colony.',
      'The shore is rocky and slippery. Stay off the top of the arch.',
      'Leave the beach before dark. It is often deserted.',
      'The beach has few facilities, so carry water and sunscreen.',
      'Check opening hours and entry fees before you go.',
    ],
  ),
  Destination(
    location: 'Appughar, Beach Road, Visakhapatnam',
    title: 'Lumbini Park',
    description:
        'A calm seaside garden with a serene Buddha at its heart. Paths fan '
        'out from the lily pond through ribbons of pink, white and green, '
        'with the Bay of Bengal just beyond the park wall. Come for a gentle '
        'walk, a family picnic or a quiet hour in the sea breeze.',
    imageUrl: 'assets/images/reel_lumbini_park.jpg',
    video: 'assets/videos/reel_lumbini_park.mp4',
    tags: [
      'Buddha Statue',
      'Flower Gardens',
      'Sea View',
      'Family Friendly',
      'Picnic Spot',
      'Photography',
    ],
    facts: const [
      ReelFact(
        Icons.route_rounded,
        'Distance',
        'About 5 km from Vizag bus stand',
      ),
      ReelFact(Icons.schedule_rounded, 'Usual hours', '9 AM to 7 PM, daily'),
      ReelFact(Icons.calendar_month_rounded, 'Season', 'November to February'),
      ReelFact(
        Icons.confirmation_number_rounded,
        'Entry',
        'About ₹10, children ₹5',
      ),
    ],
    highlights: const [
      'A seated Buddha statue in the middle of a circular lily pond',
      'Colourful flower beds radiating out from the central plaza',
      'Sea views and a cool ocean breeze along Beach Road',
      "Children's play area, gym equipment, a walking track and picnic space",
    ],
    tips: const [
      'The park is opposite the Appughar bus stop on Beach Road.',
      'There is paid parking for two-wheelers and cars.',
      'Pair it with Kailasagiri, Tenneti Park or the submarine museum.',
      'Use the dustbins and help keep the gardens clean.',
      'Hours and fees can change, so check before you go.',
    ],
  ),
  Destination(
    location: 'Yarada, Visakhapatnam',
    title: 'Yarada Beach',
    description:
        'A golden bay tucked between green hills and the open sea. The hill '
        'road winds down to a wide, quiet shore of palms, red cliffs and '
        'rolling surf, far from the bustle of the city. Stay for the golden '
        'hour, when the whole bay glows.',
    imageUrl: 'assets/images/reel_yarada_beach.jpg',
    video: 'assets/videos/reel_yarada_beach.mp4',
    tags: [
      'Hidden Gem',
      'Golden Hour',
      'Green Hills',
      'Scenic Drive',
      'Quiet Beach',
      'Photography',
    ],
    facts: const [
      ReelFact(Icons.route_rounded, 'Distance', 'About 15 km from the city'),
      ReelFact(Icons.calendar_month_rounded, 'Season', 'January to April'),
      ReelFact(Icons.confirmation_number_rounded, 'Beach entry', 'Free'),
      ReelFact(
        Icons.warning_amber_rounded,
        'Swimming',
        'Unsafe, strong currents',
      ),
    ],
    highlights: const [
      'A wide sandy bay with green hills on three sides',
      'A scenic hill road down to the shore',
      'Red cliffs, dark rocks and palm groves made for photos',
      "Close to Dolphin's Nose, about 4 km away",
    ],
    tips: const [
      'Stay out of the water. Rip currents here have caused several '
          'drownings, so follow lifeguard and police warnings.',
      'APSRTC route 16 runs to Yarada from Poorna Market via Scindia.',
      'Take care on the rocks, especially when the waves are high.',
      'Avoid July to September, when rain and high tides are common.',
      'Private areas beside the beach may charge a small entry fee.',
    ],
  ),
  Destination(
    location: 'Simhachalam Hill, Visakhapatnam',
    title: 'Simhachalam Temple',
    description:
        'A sacred hill shrine wrapped in mist and forest. Follow the winding '
        'ghat road up to the great temple of Sri Varaha Lakshmi Narasimha '
        'Swamy, whose carved stone tower rises against the green slopes. The '
        'present temple dates from the 13th century.',
    imageUrl: 'assets/images/reel_simhachalam.jpg',
    video: 'assets/videos/reel_simhachalam.mp4',
    tags: [
      'Temple',
      'Spiritual',
      'Heritage',
      'Architecture',
      'Hill Drive',
      'Misty Views',
    ],
    facts: const [
      ReelFact(
        Icons.route_rounded,
        'Distance',
        '15 to 18 km from Vizag station',
      ),
      ReelFact(
        Icons.checkroom_rounded,
        'Dress code',
        'Strictly enforced, see below',
      ),
      ReelFact(
        Icons.confirmation_number_rounded,
        'Darshan',
        'Free and paid queues',
      ),
      ReelFact(
        Icons.celebration_rounded,
        'Main festival',
        'Chandanotsavam, April or May',
      ),
    ],
    highlights: const [
      'A five-tier entrance tower covered in sculpted figures',
      'Kalinga-style shrine from the Eastern Ganga period, with hundreds of '
          'historic inscriptions',
      'A pillared hall carved with the many forms of Narasimha',
      'The deity is covered in sandalwood paste all year and seen in full '
          'only at Chandanotsavam',
    ],
    tips: const [
      'Men: dhoti, kurta-pyjama, or a shirt and trousers.',
      'Women: saree, langa voni, or churidar with a dupatta.',
      'Shorts, T-shirts and sleeveless tops are not allowed. Some sevas have '
          'stricter rules.',
      'Darshan stops for breaks during the day. Check timings before you go.',
      'Photography is not allowed inside the main temple.',
      'Drive up, take the temple bus from the foothill, or climb about '
          '1,000 steps.',
    ],
  ),
  Destination(
    location: 'Jodugullapalem, Beach Road, Visakhapatnam',
    title: 'Tenneti Park',
    description:
        'A leafy clifftop garden above the Bay of Bengal, right across from '
        'Kailasagiri. Sea views open up between the trees, steps lead down '
        'to the sand, and the stranded cargo ship MV Maa rests on the shore '
        'below.',
    imageUrl: 'assets/images/reel_tenneti_park.jpg',
    video: 'assets/videos/reel_tenneti_park.mp4',
    tags: [
      'Sea View',
      'MV Maa Ship',
      'Garden Walks',
      'Free Entry',
      'Family Friendly',
      'Photography',
    ],
    facts: const [
      ReelFact(Icons.schedule_rounded, 'Usual hours', '6 AM to 9 PM, daily'),
      ReelFact(Icons.confirmation_number_rounded, 'Entry', 'Free'),
      ReelFact(Icons.calendar_month_rounded, 'Season', 'October to March'),
      ReelFact(
        Icons.warning_amber_rounded,
        'Swimming',
        'Not advised, rocky shore',
      ),
    ],
    highlights: const [
      'Wide Bay of Bengal views from shaded garden paths',
      'MV Maa, a cargo ship that ran aground in October 2020',
      'Steps from the park straight down to the beach',
      'Named after freedom fighter Tenneti Viswanadham, whose statue stands '
          'at the entrance',
    ],
    tips: const [
      'Enjoy the sea from the shore. The beach is rocky, the waves are '
          'strong, and drownings have been reported nearby.',
      'See the ship from a distance and do not try to climb aboard.',
      'In summer, come in the evening for the sea breeze.',
      'Pair it with Kailasagiri across the road, or Lumbini Park nearby.',
      'Hours can change, so check before you go.',
    ],
  ),
];
