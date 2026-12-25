import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/home_content.dart';
import '../models/map_content.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import 'app_image.dart';

/// Shows everything the admin panel holds about a hotel or place.
Future<void> showPlaceDetailsSheet(BuildContext context, MapPlace place) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppTheme.offWhite,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (_, controller) => _PlaceDetails(place, controller),
    ),
  );
}

class _PlaceDetails extends StatelessWidget {
  final MapPlace place;
  final ScrollController controller;

  const _PlaceDetails(this.place, this.controller);

  @override
  Widget build(BuildContext context) {
    final nightly = place.pricePerNight;
    final facts = [
      if (place.rating.isNotEmpty) (Icons.star_rounded, place.rating),
      (Icons.near_me_rounded, place.distance),
      if (place.duration.isNotEmpty) (Icons.schedule_rounded, place.duration),
      if (place.bestSeason.isNotEmpty)
        (Icons.wb_sunny_rounded, 'Best: ${place.bestSeason}'),
    ];
    return ListView(
      controller: controller,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 20,
      ),
      children: [
        if (place.images.isNotEmpty)
          SizedBox(
            height: 220,
            child: PageView(
              children: [
                for (final image in place.images)
                  AppImage(image, width: double.infinity, height: 220),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (place.images.length > 1) ...[
                Text(
                  '${place.images.length} photos. Swipe to see them all.',
                  style:
                      AppTypography.caption(color: AppTheme.slateText),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                place.name,
                style: AppTypography.headingLarge(
                  color: AppTheme.darkNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                place.subtitle,
                style: AppTypography.body(color: AppTheme.slateText),
              ),
              if (nightly != null) ...[
                const SizedBox(height: 10),
                Text(
                  'From ${rupees(nightly)} per night',
                  style: AppTypography.price(color: AppTheme.primaryOrange),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  for (final (icon, text) in facts)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 15, color: AppTheme.primaryOrange),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            text,
                            style: AppTypography.label(color: AppTheme.darkNavy),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              if (place.description.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  place.description,
                  style: AppTypography.body(color: AppTheme.darkBlue),
                ),
              ],
              if (place.amenities.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'Amenities',
                  style: AppTypography.sectionTitle(color: AppTheme.darkNavy),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final amenity in place.amenities)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.iconBoxBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          amenity,
                          style: AppTypography.label(color: AppTheme.darkNavy),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _action(
                    context,
                    Icons.directions_rounded,
                    'Directions',
                    Uri.https('www.google.com', '/maps/dir/', {
                      'api': '1',
                      'destination': '${place.position.latitude},'
                          '${place.position.longitude}',
                    }),
                  ),
                  if (place.phone.isNotEmpty)
                    _action(
                      context,
                      Icons.call_rounded,
                      'Call',
                      Uri(
                        scheme: 'tel',
                        path: place.phone.replaceAll(RegExp(r'[^0-9+]'), ''),
                      ),
                    ),
                  if (Uri.tryParse(place.website) case final website?
                      when website.scheme == 'https')
                    _action(
                      context,
                      Icons.language_rounded,
                      'Website',
                      website,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _action(BuildContext context, IconData icon, String label, Uri uri) {
    return OutlinedButton.icon(
      onPressed: () async {
        var opened = false;
        try {
          opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
        } catch (error) {
          debugPrint('$label could not be opened: $error');
        }
        if (opened || !context.mounted) return;
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            content: Text(
              uri.scheme == 'tel'
                  ? 'This phone cannot make calls. The number is ${place.phone}.'
                  : 'No app on this phone can open this.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      },
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.primaryOrange,
        side: const BorderSide(color: AppTheme.softBorder),
      ),
    );
  }
}
