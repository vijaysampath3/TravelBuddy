import 'package:flutter/foundation.dart';

class TripCartItem {
  final String id;
  final String title;
  final String subtitle;
  final String imagePath;
  final String dateLabel;
  final String timeslot;
  final int adults;
  final int children;
  final int infants;
  final int totalPrice;

  /// The trip's days, for sorting and reports; [dateLabel] is what is shown.
  final DateTime? startDate;
  final DateTime? endDate;

  const TripCartItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.dateLabel,
    required this.timeslot,
    required this.adults,
    required this.children,
    required this.infants,
    required this.totalPrice,
    this.startDate,
    this.endDate,
  });

  int get totalGuests => adults + children + infants;

  String get guestSummary {
    final parts = <String>[];
    if (adults > 0) parts.add('$adults Adult${adults > 1 ? 's' : ''}');
    if (children > 0) parts.add('$children Child${children > 1 ? 'ren' : ''}');
    if (infants > 0) parts.add('$infants Infant${infants > 1 ? 's' : ''}');
    return parts.join(', ');
  }
}

class TripCartStore {
  TripCartStore._();
  static final TripCartStore instance = TripCartStore._();

  final ValueNotifier<List<TripCartItem>> itemsNotifier =
      ValueNotifier<List<TripCartItem>>([]);

  List<TripCartItem> get items => itemsNotifier.value;

  int get totalAmount =>
      items.fold<int>(0, (sum, item) => sum + item.totalPrice);

  void addItem(TripCartItem item) {
    itemsNotifier.value = [...itemsNotifier.value, item];
  }

  void removeItem(String id) {
    itemsNotifier.value =
        itemsNotifier.value.where((item) => item.id != id).toList();
  }

  void clear() {
    itemsNotifier.value = [];
  }
}
