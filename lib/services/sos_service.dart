import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../supabase/supabase_config.dart';

enum SosPhase {
  idle,

  /// The button was pressed but the team has not received the alert yet.
  sending,

  /// The alert is in the admin panel.
  sent,

  /// Someone on the team has seen it.
  acknowledged,

  /// The team closed it.
  resolved,
}

enum SosLocationIssue { turnedOff, denied, unavailable }

enum SosCancelResult {
  cancelled,

  /// Stopped on this phone. The alert had not been confirmed as received.
  stoppedUnconfirmed,

  /// The team has the alert and could not be told, so it is still active.
  failed,
}

@immutable
class SosPosition {
  const SosPosition({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.at,
  });

  final double latitude;
  final double longitude;

  /// Metres.
  final double accuracy;
  final DateTime at;

  Map<String, Object> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'at': at.toUtc().toIso8601String(),
      };
}

/// Who to help, as far as the app knows. Empty values are left out.
@immutable
class SosContact {
  const SosContact({
    this.name = '',
    this.phone = '',
    this.emergencyName = '',
    this.emergencyPhone = '',
  });

  final String name;
  final String phone;
  final String emergencyName;
  final String emergencyPhone;

  Map<String, String> toJson() => {
        'name': name,
        'phone': phone,
        'emergency_name': emergencyName,
        'emergency_phone': emergencyPhone,
      }..removeWhere((_, value) => value.trim().isEmpty);
}

class SosLocationException implements Exception {
  const SosLocationException(this.issue);
  final SosLocationIssue issue;
}

/// Finds the phone. A new one is made for each alert, so permission is asked
/// for at most once per alert.
class SosLocator {
  bool _asked = false;

  Future<SosPosition?> lastKnown() async {
    final permission = await Geolocator.checkPermission();
    if (!_allowed(permission)) return null;
    final position = await Geolocator.getLastKnownPosition();
    return position == null ? null : _convert(position);
  }

  /// Throws [SosLocationException] when the phone cannot be located.
  Future<SosPosition> current() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && !_asked) {
      _asked = true;
      permission = await Geolocator.requestPermission();
    }
    if (!_allowed(permission)) {
      throw const SosLocationException(SosLocationIssue.denied);
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const SosLocationException(SosLocationIssue.turnedOff);
    }
    return _convert(await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 20),
      ),
    ));
  }

  static bool _allowed(LocationPermission permission) =>
      permission == LocationPermission.always ||
      permission == LocationPermission.whileInUse;

  static SosPosition _convert(Position position) => SosPosition(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        at: position.timestamp,
      );
}

typedef SosSender = Future<Map<String, dynamic>> Function(
    Map<String, Object> body);

/// Sends an emergency alert to the admin panel and keeps the location there up
/// to date until the alert is cancelled or the team closes it.
///
/// It lives outside the SOS screen so that leaving the screen does not stop an
/// alert. It only runs while the app is open.
class SosService extends ChangeNotifier {
  SosService({
    required SosSender send,
    required SosLocator Function() locator,
    required String? Function() uid,
  })  : _send = send,
        _newLocator = locator,
        _uid = uid;

  static final SosService instance = SosService(
    send: _postToServer,
    locator: SosLocator.new,
    uid: _firebaseUid,
  );

  static const updateEvery = Duration(seconds: 15);
  static const retryAfter = Duration(seconds: 5);

  final SosSender _send;
  final SosLocator Function() _newLocator;
  final String? Function() _uid;

  SosPhase _phase = SosPhase.idle;
  String? _code;
  SosPosition? _position;
  SosLocationIssue? _locationIssue;
  bool _lastSendFailed = false;
  bool _positionDelivered = false;
  bool _cancelling = false;

  String _id = '';
  String? _startedBy;
  SosContact _contact = const SosContact();

  /// Changes whenever an alert starts or ends, so late replies are ignored.
  int _run = 0;
  Timer? _reportTimer;
  Timer? _locateTimer;
  Future<void>? _inFlight;

  SosPhase get phase => _phase;

  /// For example SOS-000123. Null until the team has the alert.
  String? get code => _code;
  SosPosition? get position => _position;
  SosLocationIssue? get locationIssue => _locationIssue;

  /// The latest attempt did not get through. It is retried automatically.
  bool get lastSendFailed => _lastSendFailed;

  /// The team has a location for this alert.
  bool get positionDelivered => _positionDelivered;
  bool get isCancelling => _cancelling;
  bool get isActive =>
      _phase == SosPhase.sending ||
      _phase == SosPhase.sent ||
      _phase == SosPhase.acknowledged;

  void start(SosContact contact) {
    if (isActive) return;
    _reset(SosPhase.sending);
    _id = _newUuid();
    _startedBy = _uid();
    _contact = contact;
    notifyListeners();
    // The alert goes out at once; the location follows as soon as it is known.
    _report();
    unawaited(_locate(_run, _newLocator(), first: true));
  }

  Future<SosCancelResult> cancel() async {
    if (!isActive || _cancelling) return SosCancelResult.failed;
    final run = _run;
    _cancelling = true;
    _reportTimer?.cancel();
    notifyListeners();
    // A report still on its way must not arrive after the cancellation.
    await _inFlight;
    if (run != _run) return SosCancelResult.cancelled;
    var told = false;
    try {
      await _send({'action': 'cancel'});
      told = true;
    } catch (error) {
      debugPrint('SOS cancel failed: $error');
    }
    if (run != _run) return SosCancelResult.cancelled;
    if (!told && _code != null) {
      _cancelling = false;
      _lastSendFailed = true;
      notifyListeners();
      _report();
      return SosCancelResult.failed;
    }
    _reset(SosPhase.idle);
    notifyListeners();
    return told
        ? SosCancelResult.cancelled
        : SosCancelResult.stoppedUnconfirmed;
  }

  /// Stops sending, for example on sign-out. The team keeps the alert.
  void stop() {
    if (_phase == SosPhase.idle) return;
    _reset(SosPhase.idle);
    notifyListeners();
  }

  void _reset(SosPhase phase) {
    _run++;
    _reportTimer?.cancel();
    _locateTimer?.cancel();
    _inFlight = null;
    _phase = phase;
    _code = null;
    _position = null;
    _locationIssue = null;
    _lastSendFailed = false;
    _positionDelivered = false;
    _cancelling = false;
  }

  /// Sends the alert now, unless a request is already on its way.
  void _report() {
    if (_inFlight != null || _cancelling) return;
    _reportTimer?.cancel();
    final request = _sendReport(_run);
    _inFlight = request;
  }

  Future<void> _sendReport(int run) async {
    // Never raise someone's alert in the name of the next person to sign in.
    if (_uid() != _startedBy) {
      stop();
      return;
    }
    final position = _position;
    var ok = false;
    try {
      final reply = await _send({
        'action': 'report',
        'id': _id,
        ..._contact.toJson(),
        'position': ?position?.toJson(),
      });
      if (run != _run) return;
      // Someone with an alert already open continues that one.
      _id = reply['id'] as String;
      _code = reply['code'] as String;
      if (position != null) _positionDelivered = true;
      switch (reply['status']) {
        case 'resolved':
          final code = _code;
          _reset(SosPhase.resolved);
          _code = code;
          notifyListeners();
          return;
        case 'cancelled':
          stop();
          return;
        case 'acknowledged':
          _phase = SosPhase.acknowledged;
        default:
          _phase = SosPhase.sent;
      }
      ok = true;
    } catch (error) {
      debugPrint('SOS report failed: $error');
      if (run != _run) return;
    }
    _lastSendFailed = !ok;
    _inFlight = null;
    notifyListeners();
    if (_cancelling) return;
    if (ok && !_positionDelivered && _position != null) {
      // The first location arrived while this request was on its way.
      _report();
    } else {
      _reportTimer = Timer(ok ? updateEvery : retryAfter, _report);
    }
  }

  Future<void> _locate(int run, SosLocator locator, {bool first = false}) async {
    if (first) {
      try {
        // Usually instant, and better than nothing while GPS warms up.
        final known = await locator.lastKnown();
        if (run != _run) return;
        if (known != null) _setPosition(known);
      } catch (_) {
        // Not every platform keeps one.
      }
    }
    if (run != _run) return;
    try {
      final position = await locator.current();
      if (run != _run) return;
      _locationIssue = null;
      _setPosition(position);
    } catch (error) {
      if (run != _run) return;
      _locationIssue = error is SosLocationException
          ? error.issue
          : SosLocationIssue.unavailable;
      notifyListeners();
    }
    _locateTimer = Timer(
      _locationIssue == null ? updateEvery : retryAfter,
      () => _locate(run, locator),
    );
  }

  void _setPosition(SosPosition position) {
    _position = position;
    notifyListeners();
    if (!_positionDelivered) _report();
  }

  static String _newUuid() {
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

  static String? _firebaseUid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> _postToServer(
    Map<String, Object> body,
  ) async {
    if (!SupabaseEnvConfig.isConfigured) {
      throw StateError('Supabase is not configured.');
    }
    const limit = Duration(seconds: 15);
    final token =
        await FirebaseAuth.instance.currentUser?.getIdToken().timeout(limit);
    if (token == null) throw StateError('Not signed in.');
    final response = await http
        .post(
          Uri.parse('${SupabaseEnvConfig.url}/functions/v1/app-sos'),
          headers: {
            'apikey': SupabaseEnvConfig.anonKey,
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(limit);
    if (response.statusCode != 200) {
      throw http.ClientException('app-sos returned ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
