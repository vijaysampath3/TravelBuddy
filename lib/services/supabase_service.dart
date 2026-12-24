import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/traveller_registration_data.dart';
import '../supabase/supabase_config.dart';

/// Lightweight Supabase Auth + PostgREST client for the existing schema:
/// - `traveller_profiles`
/// - `buddy_preferences`
/// - `travel_plans`
///
/// All three tables reference `auth.users.id` (UUID). When signing up or
/// logging in with email & password, this service syncs a Supabase Auth
/// session so inserts/reads satisfy foreign-key and RLS policies.
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  static const String _accessTokenKey = 'supabase.accessToken';
  static const String _refreshTokenKey = 'supabase.refreshToken';
  static const String _userIdKey = 'supabase.userId';
  static const String _userEmailKey = 'supabase.userEmail';
  static const String _pendingPrefix = 'supabase.pendingTraveller.';

  // The database only accepts these codes; the screens use the labels.
  static const Map<String, String> _genderCodes = {
    'Male': 'male',
    'Female': 'female',
    'Other': 'other',
    'Prefer not to say': 'prefer_not_to_say',
  };
  static const Map<String, String> _preferredGenderCodes = {
    'Male': 'male',
    'Female': 'female',
    'Other': 'other',
    'No Preference': 'any',
  };
  static const Map<String, String> _durationCodes = {
    'A few hours': 'few_hours',
    'Half a day': 'half_day',
    '1 day': 'one_day',
    '2\u20133 days': 'two_three_days',
    'Customizable': 'customizable',
  };

  /// Null when there is no matching code, so one unexpected value does not
  /// make the database reject the whole row.
  static String? _toCode(Map<String, String> codes, String label) =>
      codes[label.trim()];

  static String _toLabel(Map<String, String> codes, String code) {
    for (final entry in codes.entries) {
      if (entry.value == code) return entry.key;
    }
    return code;
  }

  String? _accessToken;
  String? _refreshToken;
  String? _userId;
  String? _userEmail;
  bool _loadedPrefs = false;

  bool get isConfigured => SupabaseEnvConfig.isConfigured;
  String? get userId => _userId;
  String? get userEmail => _userEmail;
  bool get hasSession => _accessToken != null && _userId != null;

  Future<void> _loadPrefs() async {
    if (_loadedPrefs) return;
    _loadedPrefs = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _accessToken = prefs.getString(_accessTokenKey);
      _refreshToken = prefs.getString(_refreshTokenKey);
      _userId = prefs.getString(_userIdKey);
      _userEmail = prefs.getString(_userEmailKey);
    } catch (_) {}
  }

  Future<void> _persistSession({
    required String accessToken,
    required String? refreshToken,
    required String userId,
    required String? email,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _userId = userId;
    _userEmail = email;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_accessTokenKey, accessToken);
      if (refreshToken != null) {
        await prefs.setString(_refreshTokenKey, refreshToken);
      }
      await prefs.setString(_userIdKey, userId);
      if (email != null) {
        await prefs.setString(_userEmailKey, email);
      }
    } catch (_) {}
  }

  Map<String, String> _headers({bool usePreferUpsert = false}) {
    final token = _accessToken ?? SupabaseEnvConfig.anonKey;
    return {
      'apikey': SupabaseEnvConfig.anonKey,
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      if (usePreferUpsert) 'Prefer': 'resolution=merge-duplicates,return=representation',
    };
  }

  /// Signs in to Supabase Auth with email & password. If the user does not
  /// exist yet in Supabase Auth, attempts sign-up automatically so the app
  /// obtains a valid `auth.users.id` UUID for the database foreign keys.
  Future<bool> ensureAuthSession({
    required String email,
    required String password,
    String? fullName,
  }) async {
    if (!isConfigured) {
      debugPrint('SupabaseService: missing VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY.');
      return false;
    }

    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty || password.isEmpty) return false;

    final hasSession =
        await _signInWithPassword(normalizedEmail, password) ||
            await _signUp(normalizedEmail, password, fullName: fullName);
    if (hasSession) {
      await _savePending(normalizedEmail);
      return true;
    }

    // Never leave another person's saved session in place for this one.
    await _loadPrefs();
    if (_userEmail?.toLowerCase() != normalizedEmail.toLowerCase()) {
      await signOut();
    }
    return false;
  }

  Future<bool> _signInWithPassword(String email, String password) async {
    try {
      final uri = Uri.parse(
        '${SupabaseEnvConfig.url}/auth/v1/token?grant_type=password',
      );
      final response = await http.post(
        uri,
        headers: {
          'apikey': SupabaseEnvConfig.anonKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return _storeAuthResponse(response.body, fallbackEmail: email);
      }
      debugPrint('Supabase signIn status=${response.statusCode}: ${response.body}');
    } catch (e) {
      debugPrint('Supabase signIn error: $e');
    }
    return false;
  }

  Future<bool> _signUp(
    String email,
    String password, {
    String? fullName,
  }) async {
    try {
      final uri = Uri.parse('${SupabaseEnvConfig.url}/auth/v1/signup');
      final response = await http.post(
        uri,
        headers: {
          'apikey': SupabaseEnvConfig.anonKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
          if (fullName != null && fullName.trim().isNotEmpty)
            'data': {'full_name': fullName.trim()},
        }),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final stored = _storeAuthResponse(response.body, fallbackEmail: email);
        if (stored) return true;
        // Fallback: email confirmation may be disabled or already created
        return _signInWithPassword(email, password);
      }
      debugPrint('Supabase signUp status=${response.statusCode}: ${response.body}');
    } catch (e) {
      debugPrint('Supabase signUp error: $e');
    }
    return false;
  }

  bool _storeAuthResponse(String rawBody, {String? fallbackEmail}) {
    try {
      final decoded = jsonDecode(rawBody) as Map<String, dynamic>;
      final token = decoded['access_token'] as String?;
      final refresh = decoded['refresh_token'] as String?;
      final userMap = decoded['user'] as Map<String, dynamic>?;
      final uid = userMap?['id'] as String?;
      final mail = (userMap?['email'] as String?) ?? fallbackEmail;
      if (token != null && uid != null) {
        _persistSession(
          accessToken: token,
          refreshToken: refresh,
          userId: uid,
          email: mail,
        );
        return true;
      }
    } catch (e) {
      debugPrint('Supabase auth parse error: $e');
    }
    return false;
  }

  Future<bool> _refreshSession() async {
    if (!isConfigured || _refreshToken == null) return false;
    try {
      final uri = Uri.parse(
        '${SupabaseEnvConfig.url}/auth/v1/token?grant_type=refresh_token',
      );
      final response = await http.post(
        uri,
        headers: {
          'apikey': SupabaseEnvConfig.anonKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'refresh_token': _refreshToken}),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return _storeAuthResponse(response.body, fallbackEmail: _userEmail);
      }
    } catch (e) {
      debugPrint('Supabase refresh error: $e');
    }
    return false;
  }

  /// Upserts `traveller_profiles`, `buddy_preferences`, and `travel_plans`
  /// using the exact column names of the Supabase schema.
  ///
  /// Without a session, such as before the email is confirmed, the details are
  /// kept on the device and saved at the next email sign-in.
  Future<bool> saveTravellerData(TravellerRegistrationData data) async {
    if (!isConfigured) return false;
    await _loadPrefs();

    final nowIso = DateTime.now().toUtc().toIso8601String();
    final dob = data.dateOfBirth;
    final dobStr = dob == null
        ? null
        : '${dob.year.toString().padLeft(4, '0')}-'
            '${dob.month.toString().padLeft(2, '0')}-'
            '${dob.day.toString().padLeft(2, '0')}';

    final phone = data.phoneNumber.trim().isEmpty
        ? null
        : '${data.countryCode.trim()} ${data.phoneNumber.trim()}'.trim();

    final profilePayload = <String, dynamic>{
      'full_name': data.fullName.trim(),
      'nationality': data.nationality.trim().isEmpty ? null : data.nationality.trim(),
      'date_of_birth': dobStr,
      'gender': _toCode(_genderCodes, data.gender),
      'phone_number': phone,
      'email': data.email.trim().isEmpty ? _userEmail : data.email.trim(),
      'updated_at': nowIso,
    };

    final prefsPayload = <String, dynamic>{
      'languages': data.languagesKnown,
      'preferred_age_min': data.preferredAgeMin,
      'preferred_age_max': data.preferredAgeMax,
      'preferred_gender':
          _toCode(_preferredGenderCodes, data.preferredGender),
      'preferred_backgrounds': data.buddyBackground.trim().isEmpty
          ? <String>[]
          : <String>[data.buddyBackground.trim()],
      'interests': data.interests,
      'updated_at': nowIso,
    };

    final flexibleDates = data.stayDuration.toLowerCase().contains('custom');
    final planPayload = <String, dynamic>{
      'duration': _toCode(_durationCodes, data.stayDuration) ?? 'customizable',
      'travel_purposes': data.travelPurpose.trim().isEmpty
          ? <String>[]
          : <String>[data.travelPurpose.trim()],
      'flexible_dates': flexibleDates,
      'updated_at': nowIso,
    };

    // Do not store a made-up plan when the user has not chosen anything.
    final hasPlan = data.stayDuration.trim().isNotEmpty ||
        data.travelPurpose.trim().isNotEmpty;
    final payload = <String, dynamic>{
      'profile': profilePayload,
      'preferences': prefsPayload,
      if (hasPlan) 'plan': planPayload,
    };

    final email = (_userEmail ?? data.email).trim();
    if (_userId == null) {
      await _storePending(email, payload);
      return false;
    }
    final ok = await _savePayload(payload);
    if (ok) await _clearPending(email);
    return ok;
  }

  Future<bool> _savePayload(Map<String, dynamic> payload) async {
    final uid = _userId;
    if (uid == null) return false;
    Map<String, dynamic> row(String key) => <String, dynamic>{
          ...payload[key] as Map<String, dynamic>,
          'user_id': uid,
        };

    var ok = await _upsertTable('traveller_profiles', row('profile'), onConflict: 'user_id');
    if (!ok && await _refreshSession()) {
      ok = await _upsertTable('traveller_profiles', row('profile'), onConflict: 'user_id');
    }
    await _upsertTable('buddy_preferences', row('preferences'), onConflict: 'user_id');
    if (payload['plan'] != null) await _saveTravelPlan(uid, row('plan'));
    return ok;
  }

  // Keyed by email so one person's details are never saved to another account.
  String _pendingKey(String email) =>
      '$_pendingPrefix${email.trim().toLowerCase()}';

  Future<void> _storePending(String email, Map<String, dynamic> payload) async {
    if (email.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pendingKey(email), jsonEncode(payload));
    } catch (e) {
      debugPrint('Could not keep unsaved traveller details: $e');
    }
  }

  Future<void> _clearPending(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pendingKey(email));
    } catch (_) {}
  }

  Future<void> _savePending(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_pendingKey(email));
      if (raw == null) return;
      final payload = jsonDecode(raw) as Map<String, dynamic>;
      if (await _savePayload(payload)) await _clearPending(email);
    } catch (e) {
      debugPrint('Could not save the pending traveller details: $e');
    }
  }

  Future<bool> _upsertTable(
    String table,
    Map<String, dynamic> body, {
    required String onConflict,
  }) async {
    try {
      final uri = Uri.parse(
        '${SupabaseEnvConfig.url}/rest/v1/$table?on_conflict=$onConflict',
      );
      final response = await http.post(
        uri,
        headers: _headers(usePreferUpsert: true),
        body: jsonEncode(body),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      }
      debugPrint('Supabase upsert $table failed (${response.statusCode}): ${response.body}');
    } catch (e) {
      debugPrint('Supabase upsert $table error: $e');
    }
    return false;
  }

  Future<void> _saveTravelPlan(
    String uid,
    Map<String, dynamic> payload,
  ) async {
    try {
      final existingUri = Uri.parse(
        '${SupabaseEnvConfig.url}/rest/v1/travel_plans'
        '?user_id=eq.$uid&select=id&order=updated_at.desc&limit=1',
      );
      final existingResp = await http.get(existingUri, headers: _headers());
      if (existingResp.statusCode >= 200 && existingResp.statusCode < 300) {
        final list = jsonDecode(existingResp.body) as List<dynamic>;
        if (list.isNotEmpty) {
          final id = (list.first as Map<String, dynamic>)['id'];
          final patchUri = Uri.parse(
            '${SupabaseEnvConfig.url}/rest/v1/travel_plans?id=eq.$id',
          );
          await http.patch(
            patchUri,
            headers: _headers(),
            body: jsonEncode(payload),
          );
          return;
        }
      }
      final insertUri = Uri.parse('${SupabaseEnvConfig.url}/rest/v1/travel_plans');
      await http.post(
        insertUri,
        headers: _headers(),
        body: jsonEncode(payload),
      );
    } catch (e) {
      debugPrint('Supabase travel_plans save error: $e');
    }
  }

  /// Fetches `traveller_profiles`, `buddy_preferences`, and the latest
  /// `travel_plans` row for the logged-in user and hydrates [target].
  Future<bool> loadTravellerDataInto(
    TravellerRegistrationData target, {
    String? emailHint,
  }) async {
    if (!isConfigured) return false;
    await _loadPrefs();

    final uid = _userId;
    final mail = emailHint?.trim().isNotEmpty == true
        ? emailHint!.trim()
        : (_userEmail ?? target.email.trim());

    Map<String, dynamic>? profileRow;
    if (uid != null) {
      profileRow = await _fetchSingle(
        'traveller_profiles',
        'user_id=eq.$uid&limit=1',
      );
    }
    if (profileRow == null && mail.isNotEmpty) {
      profileRow = await _fetchSingle(
        'traveller_profiles',
        'email=eq.${Uri.encodeQueryComponent(mail)}&limit=1',
      );
    }

    if (profileRow == null) return false;

    final resolvedUid = (profileRow['user_id'] as String?) ?? uid;
    _applyProfileRow(target, profileRow);

    if (resolvedUid != null) {
      final prefsRow = await _fetchSingle(
        'buddy_preferences',
        'user_id=eq.$resolvedUid&limit=1',
      );
      if (prefsRow != null) {
        _applyPreferencesRow(target, prefsRow);
      }

      final planRow = await _fetchSingle(
        'travel_plans',
        'user_id=eq.$resolvedUid&order=updated_at.desc&limit=1',
      );
      if (planRow != null) {
        _applyTravelPlanRow(target, planRow);
      }
    }

    return true;
  }

  Future<Map<String, dynamic>?> _fetchSingle(String table, String query) async {
    try {
      final uri = Uri.parse('${SupabaseEnvConfig.url}/rest/v1/$table?$query');
      final response = await http.get(uri, headers: _headers());
      if (response.statusCode == 401 && await _refreshSession()) {
        final retry = await http.get(uri, headers: _headers());
        if (retry.statusCode >= 200 && retry.statusCode < 300) {
          final rows = jsonDecode(retry.body) as List<dynamic>;
          if (rows.isNotEmpty) return rows.first as Map<String, dynamic>;
        }
        return null;
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final rows = jsonDecode(response.body) as List<dynamic>;
        if (rows.isNotEmpty) return rows.first as Map<String, dynamic>;
      } else {
        debugPrint('Supabase fetch $table failed (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      debugPrint('Supabase fetch $table error: $e');
    }
    return null;
  }

  void _applyProfileRow(
    TravellerRegistrationData target,
    Map<String, dynamic> row,
  ) {
    final fullName = row['full_name'] as String?;
    final email = row['email'] as String?;
    final nationality = row['nationality'] as String?;
    final gender = row['gender'] as String?;
    final rawPhone = row['phone_number'] as String?;
    final rawDob = row['date_of_birth'] as String?;

    if (fullName != null && fullName.trim().isNotEmpty) {
      target.fullName = fullName.trim();
    }
    if (email != null && email.trim().isNotEmpty) {
      target.email = email.trim();
    }
    if (nationality != null && nationality.trim().isNotEmpty) {
      target.nationality = nationality.trim();
    }
    if (gender != null && gender.trim().isNotEmpty) {
      target.gender = _toLabel(_genderCodes, gender.trim());
    }
    if (rawPhone != null && rawPhone.trim().isNotEmpty) {
      final parts = rawPhone.trim().split(' ');
      if (parts.length > 1 && parts.first.startsWith('+')) {
        target.countryCode = parts.first;
        target.phoneNumber = parts.sublist(1).join(' ');
      } else {
        target.phoneNumber = rawPhone.trim();
      }
    }
    if (rawDob != null && rawDob.trim().isNotEmpty) {
      final parsed = DateTime.tryParse(rawDob.trim());
      if (parsed != null) target.dateOfBirth = parsed;
    }
  }

  void _applyPreferencesRow(
    TravellerRegistrationData target,
    Map<String, dynamic> row,
  ) {
    final langs = row['languages'];
    if (langs is List) {
      target.languagesKnown = langs.map((e) => e.toString()).toList();
    }
    final minAge = row['preferred_age_min'];
    if (minAge is int) target.preferredAgeMin = minAge;
    final maxAge = row['preferred_age_max'];
    if (maxAge is int) target.preferredAgeMax = maxAge;
    final prefGender = row['preferred_gender'] as String?;
    if (prefGender != null && prefGender.trim().isNotEmpty) {
      target.preferredGender =
          _toLabel(_preferredGenderCodes, prefGender.trim());
    }
    final backgrounds = row['preferred_backgrounds'];
    if (backgrounds is List && backgrounds.isNotEmpty) {
      target.buddyBackground = backgrounds.first.toString();
    }
    final interests = row['interests'];
    if (interests is List) {
      target.interests = interests.map((e) => e.toString()).toList();
    }
  }

  void _applyTravelPlanRow(
    TravellerRegistrationData target,
    Map<String, dynamic> row,
  ) {
    final duration = row['duration'] as String?;
    if (duration != null && duration.trim().isNotEmpty) {
      target.stayDuration = _toLabel(_durationCodes, duration.trim());
    }
    final purposes = row['travel_purposes'];
    if (purposes is List && purposes.isNotEmpty) {
      target.travelPurpose = purposes.first.toString();
    }
  }

  Future<void> signOut() async {
    _accessToken = null;
    _refreshToken = null;
    _userId = null;
    _userEmail = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_accessTokenKey);
      await prefs.remove(_refreshTokenKey);
      await prefs.remove(_userIdKey);
      await prefs.remove(_userEmailKey);
    } catch (_) {}
  }
}
