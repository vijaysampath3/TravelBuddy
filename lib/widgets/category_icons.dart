import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Icons the admin panel offers for a category. Keep the names in step with
/// `src/lib/categoryIcons.ts` in the panel.
const _icons = <String, IconData>{
  'explore': Icons.explore_rounded,
  'hotel': Icons.apartment_rounded,
  'bed': Icons.bed_rounded,
  'bus': Icons.directions_bus_rounded,
  'train': Icons.train_rounded,
  'flight': Icons.flight_rounded,
  'boat': Icons.directions_boat_rounded,
  'car': Icons.directions_car_rounded,
  'bike': Icons.pedal_bike_rounded,
  'key': Icons.vpn_key_rounded,
  'food': Icons.restaurant_rounded,
  'coffee': Icons.local_cafe_rounded,
  'beach': Icons.beach_access_rounded,
  'mountain': Icons.terrain_rounded,
  'nature': Icons.eco_rounded,
  'heritage': Icons.account_balance_rounded,
  'camera': Icons.photo_camera_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'ticket': Icons.confirmation_number_rounded,
  'event': Icons.celebration_rounded,
  'map': Icons.map_rounded,
  'calendar': Icons.calendar_month_rounded,
  'people': Icons.groups_rounded,
  'star': Icons.star_rounded,
  'heart': Icons.favorite_rounded,
  'grid': Icons.grid_view_rounded,
};

IconData categoryIcon(String name) => _icons[name] ?? Icons.grid_view_rounded;

/// Reads a colour like #FF5E36.
Color categoryColor(String hex) {
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return value == null ? AppTheme.primaryOrange : Color(0xFF000000 | value);
}
