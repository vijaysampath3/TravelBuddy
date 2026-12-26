import 'package:flutter/foundation.dart';

import '../models/trip_booking.dart';
import 'app_functions.dart';

typedef BookingSender = Future<Map<String, dynamic>> Function(
    Map<String, Object?> body);

/// The traveller's booked trips, kept in Supabase.
class BookingService extends ChangeNotifier {
  BookingService({required BookingSender send}) : _send = send;

  static BookingService instance = BookingService(
    send: (body) => AppFunctions.post('app-bookings', body),
  );

  final BookingSender _send;

  /// Null until the trips have been loaded.
  List<TripBooking>? _bookings;
  bool _failed = false;

  /// Changes on sign-out, so a late reply cannot show someone else's trips.
  int _session = 0;

  List<TripBooking>? get bookings => _bookings;

  /// The latest attempt to load the trips did not get through.
  bool get failed => _failed;

  Future<void> load() async {
    final session = _session;
    try {
      final reply = await _send({'action': 'list'});
      final loaded = [
        for (final row in reply['bookings'] as List)
          TripBooking.fromJson(row as Map<String, dynamic>),
      ];
      if (session != _session) return;
      _bookings = loaded;
      _failed = false;
    } catch (error) {
      debugPrint('Bookings could not be loaded: $error');
      if (session != _session) return;
      _failed = true;
    }
    notifyListeners();
  }

  /// Saves a booking and returns it with its code. Throws if it was not
  /// saved; sending the same id again never books twice.
  Future<TripBooking> create(Map<String, Object?> booking) async {
    final session = _session;
    final reply = await _send({'action': 'create', 'booking': booking});
    final saved =
        TripBooking.fromJson(reply['booking'] as Map<String, dynamic>);
    if (session == _session && _bookings != null) {
      _bookings = [
        saved,
        ..._bookings!.where((other) => other.id != saved.id),
      ];
      notifyListeners();
    }
    return saved;
  }

  void clear() {
    _session++;
    _bookings = null;
    _failed = false;
    notifyListeners();
  }
}
