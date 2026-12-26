import 'dart:math';

/// A trip the traveller has booked, as saved on the server.
class TripBooking {
  TripBooking.fromJson(Map<String, dynamic> json)
      : id = json['id'] as String,
        code = json['booking_code'] as String,
        title = json['title'] as String,
        subtitle = json['subtitle'] as String? ?? '',
        image = json['image'] as String? ?? '',
        dateLabel = json['date_label'] as String,
        startDate = DateTime.tryParse(json['start_date'] as String? ?? ''),
        endDate = DateTime.tryParse(json['end_date'] as String? ?? ''),
        timeslot = json['timeslot'] as String? ?? '',
        adults = json['adults'] as int,
        children = json['children'] as int,
        infants = json['infants'] as int,
        travellers = [
          for (final traveller in json['travellers'] as List? ?? const [])
            (traveller as Map)['name'] as String,
        ],
        addons = [...(json['addons'] as List? ?? const []).cast<String>()],
        total = json['total'] as int,
        paymentMethod = json['payment_method'] as String;

  final String id;

  /// For example TB-000123.
  final String code;
  final String title;
  final String subtitle;
  final String image;
  final String dateLabel;
  final DateTime? startDate;
  final DateTime? endDate;
  final String timeslot;
  final int adults;
  final int children;
  final int infants;
  final List<String> travellers;
  final List<String> addons;
  final int total;
  final String paymentMethod;

  String get when => [
        dateLabel,
        if (timeslot.isNotEmpty) timeslot,
      ].join(' • ');

  /// A trip stays upcoming until its last day is over.
  bool isPast(DateTime now) {
    final last = endDate ?? startDate;
    return last != null &&
        last.isBefore(DateTime(now.year, now.month, now.day));
  }
}

/// What the traveller filled in on the way to payment.
class BookingContact {
  const BookingContact({
    required this.name,
    required this.email,
    required this.phone,
    required this.travellers,
  });

  final String name;
  final String email;
  final String phone;
  final List<({String type, String name})> travellers;
}

/// A random (version 4) UUID.
String newUuid() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = [
    for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
  ].join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
