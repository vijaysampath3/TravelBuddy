import 'package:flutter/material.dart';
import '../models/vizag_reels.dart';
import '../theme/app_theme.dart';

/// Opens the details of the reel called [title] from outside the feed.
/// [showMessage] reports adding it to, or removing it from, the trip.
Future<void> openPlaceGuide(
  BuildContext context, {
  required String title,
  required ValueChanged<String> showMessage,
}) async {
  final reel = vizagReels.where((r) => r.title == title).firstOrNull;
  if (reel == null) return;
  await showReelDetailsSheet(
    context,
    destination: reel,
    onToggleTrip: () {
      reel.addedToTrip = !reel.addedToTrip;
      showMessage(
        reel.addedToTrip
            ? 'Added ${reel.title} to your Vizag Trip'
            : 'Removed from Trip',
      );
    },
  );
}

/// Opens the full place details for a reel.
Future<void> showReelDetailsSheet(
  BuildContext context, {
  required Destination destination,
  required VoidCallback onToggleTrip,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppTheme.offWhite,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (_, scrollController) => _ReelDetails(
        destination: destination,
        scrollController: scrollController,
        onToggleTrip: () {
          Navigator.of(sheetContext).pop();
          onToggleTrip();
        },
      ),
    ),
  );
}

class _ReelDetails extends StatelessWidget {
  final Destination destination;
  final ScrollController scrollController;
  final VoidCallback onToggleTrip;

  const _ReelDetails({
    required this.destination,
    required this.scrollController,
    required this.onToggleTrip,
  });

  @override
  Widget build(BuildContext context) {
    final item = destination;
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.softBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                item.title,
                style: AppTheme.serif(fontSize: 27, height: 1.15),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppTheme.primaryOrange,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item.location,
                      style: AppTheme.sans(
                        color: AppTheme.slateText,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                item.description,
                style: AppTheme.sans(
                  color: AppTheme.darkBlue,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 20),
              for (var i = 0; i < item.facts.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _FactTile(item.facts[i])),
                        const SizedBox(width: 10),
                        Expanded(
                          child: i + 1 < item.facts.length
                              ? _FactTile(item.facts[i + 1])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
              if (item.highlights.isNotEmpty)
                _Section(
                  title: 'Highlights',
                  icon: Icons.auto_awesome_rounded,
                  lines: item.highlights,
                ),
              if (item.tips.isNotEmpty)
                _Section(
                  title: 'Good to know',
                  icon: Icons.info_outline_rounded,
                  lines: item.tips,
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: onToggleTrip,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    item.addedToTrip ? 'Remove from trip' : 'Add to trip',
                    style: AppTheme.sans(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FactTile extends StatelessWidget {
  final ReelFact fact;

  const _FactTile(this.fact);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.softBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(fact.icon, color: AppTheme.primaryOrange, size: 20),
          const SizedBox(height: 8),
          Text(
            fact.label,
            style: AppTheme.sans(color: AppTheme.slateText, fontSize: 11.5),
          ),
          const SizedBox(height: 2),
          Text(
            fact.value,
            style: AppTheme.sans(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> lines;

  const _Section({
    required this.title,
    required this.icon,
    required this.lines,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTheme.serif(fontSize: 19)),
          const SizedBox(height: 10),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(icon, color: AppTheme.primaryOrange, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      line,
                      style: AppTheme.sans(
                        color: AppTheme.darkBlue,
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
