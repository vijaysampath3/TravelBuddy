import 'package:flutter/foundation.dart';

class WishlistDestination {
  final String title;
  final String subtitle;
  final String imagePath;
  final int adultPrice;
  final int childPrice;
  final String duration;
  final String rating;

  const WishlistDestination({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    this.adultPrice = 499,
    this.childPrice = 299,
    this.duration = '2 – 3 hours',
    this.rating = '4.8 (2.1K)',
  });
}

class WishlistStore {
  WishlistStore._();
  static final WishlistStore instance = WishlistStore._();

  final ValueNotifier<List<WishlistDestination>> itemsNotifier =
      ValueNotifier<List<WishlistDestination>>([]);

  List<WishlistDestination> get items => itemsNotifier.value;

  bool contains(String title) {
    return items.any((e) => e.title == title);
  }

  /// Toggles the destination in the wishlist. Returns true if added, false if removed.
  bool toggle(WishlistDestination destination) {
    if (contains(destination.title)) {
      itemsNotifier.value =
          items.where((e) => e.title != destination.title).toList();
      return false;
    } else {
      itemsNotifier.value = [...items, destination];
      return true;
    }
  }

  void remove(String title) {
    itemsNotifier.value = items.where((e) => e.title != title).toList();
  }

  void clear() {
    itemsNotifier.value = [];
  }
}
