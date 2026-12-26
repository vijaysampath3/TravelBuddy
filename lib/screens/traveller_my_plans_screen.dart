import 'package:flutter/material.dart';

import '../models/home_content.dart' show rupees;
import '../models/trip_booking.dart';
import '../services/booking_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/app_image.dart';

/// The trips the traveller has booked: upcoming first, then past ones.
class TravellerMyPlansScreen extends StatefulWidget {
  const TravellerMyPlansScreen({super.key});

  @override
  State<TravellerMyPlansScreen> createState() => _TravellerMyPlansScreenState();
}

class _TravellerMyPlansScreenState extends State<TravellerMyPlansScreen> {
  final _service = BookingService.instance;

  @override
  void initState() {
    super.initState();
    _service.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAEEE2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAEEE2),
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppTheme.primaryOrange,
        centerTitle: true,
        title: Text('My Plans', style: AppTypography.sectionTitle()),
      ),
      body: ListenableBuilder(
        listenable: _service,
        builder: (context, _) => RefreshIndicator(
          color: AppTheme.primaryOrange,
          onRefresh: _service.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
                16, 8, 16, MediaQuery.paddingOf(context).bottom + 24),
            children: _content(),
          ),
        ),
      ),
    );
  }

  List<Widget> _content() {
    final bookings = _service.bookings;
    if (bookings == null && !_service.failed) {
      return const [
        SizedBox(height: 160),
        Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange)),
      ];
    }
    if (bookings == null) {
      return [
        _message(
          Icons.cloud_off_rounded,
          'Your trips could not be loaded',
          'Check your connection and try again.',
        ),
        Center(
          child: TextButton(
            onPressed: _service.load,
            child: Text('Try again',
                style: AppTypography.button(color: AppTheme.primaryOrange)),
          ),
        ),
      ];
    }
    if (bookings.isEmpty) {
      return [
        _message(
          Icons.luggage_rounded,
          'No trips yet',
          'Trips you book will appear here.',
        ),
      ];
    }
    final now = DateTime.now();
    final upcoming = bookings.where((b) => !b.isPast(now)).toList()
      ..sort((a, b) => (a.startDate ?? DateTime(9999))
          .compareTo(b.startDate ?? DateTime(9999)));
    final past = bookings.where((b) => b.isPast(now)).toList()
      ..sort((a, b) => b.startDate!.compareTo(a.startDate!));
    return [
      if (_service.failed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'These may be out of date. Pull down to try again.',
            style: AppTypography.bodySmall(color: AppTheme.slateText),
          ),
        ),
      for (final (title, trips) in [('Upcoming', upcoming), ('Past', past)])
        if (trips.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 10),
            child: Text(title, style: AppTypography.sectionTitle()),
          ),
          for (final trip in trips) _card(trip),
        ],
    ];
  }

  Widget _message(IconData icon, String title, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 120, 24, 8),
        child: Column(
          children: [
            Icon(icon, size: 48, color: AppTheme.primaryOrange),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style: AppTypography.sectionTitle()),
            const SizedBox(height: 6),
            Text(text,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: AppTheme.slateText)),
          ],
        ),
      );

  Widget _card(TripBooking trip) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: const Color(0xFFFFFBF7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppTheme.softBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showDetails(trip),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AppImage(trip.image, width: 84, height: 84),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle(),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          trip.when,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          trip.code,
                          style:
                              AppTypography.caption(color: AppTheme.slateText),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rupees(trip.total),
                          style:
                              AppTypography.price(color: AppTheme.primaryRed),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppTheme.slateText),
                ],
              ),
            ),
          ),
        ),
      );

  void _showDetails(TripBooking trip) {
    final guests = [
      if (trip.adults > 0) '${trip.adults} Adult${trip.adults > 1 ? 's' : ''}',
      if (trip.children > 0)
        '${trip.children} Child${trip.children > 1 ? 'ren' : ''}',
      if (trip.infants > 0)
        '${trip.infants} Infant${trip.infants > 1 ? 's' : ''}',
    ].join(', ');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFFFBF7),
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(trip.title, style: AppTypography.headingMedium()),
            if (trip.subtitle.isNotEmpty)
              Text(trip.subtitle,
                  style: AppTypography.bodySmall(color: AppTheme.slateText)),
            const SizedBox(height: 14),
            for (final (label, value) in [
              ('Booking', trip.code),
              ('Date', trip.when),
              ('Guests', guests),
              ('Travellers', trip.travellers.join('\n')),
              ('Add-ons', trip.addons.join(', ')),
              ('Total', rupees(trip.total)),
              ('Payment method', trip.paymentMethod),
            ])
              if (value.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(label,
                            style: AppTypography.label(
                                color: AppTheme.slateText)),
                      ),
                      Expanded(
                          child:
                              Text(value, style: AppTypography.bodySmall())),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
