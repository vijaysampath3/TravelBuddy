import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/home_content.dart';
import '../models/map_content.dart';
import '../models/vizag_reels.dart';
import '../supabase/supabase_config.dart';

/// Content managed in the admin panel.
///
/// The last good copy is kept on the phone, so it still works offline. This
/// never throws: if loading fails, what is already showing stays.
class RemoteContent<T> {
  final String _cacheKey;

  /// Table to query parameters. The rows of each reach [_parse] in this order.
  final Map<String, Map<String, String>> _tables;

  /// Turns the rows into content, or null if there is nothing to show.
  final T? Function(List<List<dynamic>> tables) _parse;
  final ValueNotifier<T> content;

  RemoteContent._(this._cacheKey, this._tables, this._parse, T bundled)
      : content = ValueNotifier<T>(bundled);

  /// What the Home screen shows.
  static final home = RemoteContent<HomeContent>._(
    'home_content_v2',
    const {
      'app_content_sections': {
        'select': 'key,title,is_visible,items:app_media_items('
            'title,subtitle,badge_text,caption,slogan,distance_label,'
            'rating_label,duration_label,adult_price,child_price,tags,'
            'image_url,ends_at,icon,color,link)',
        'screen': 'eq.home',
        'items.order': 'sort_order.asc,created_at.asc',
      },
    },
    (tables) {
      final loaded = HomeContent.fromJson(tables[0]);
      return loaded.isEmpty ? null : loaded;
    },
    HomeContent.bundled,
  );

  /// The places, tags and hotels on the Explore map.
  static final map = RemoteContent<MapContent>._(
    'map_content_v1',
    const {
      'place_tags': {'select': 'id,name', 'order': 'sort_order.asc'},
      'destinations': {
        'select': 'id,name,description,city,latitude,longitude,category,'
            'subtitle,rating_label,duration_label,distance_label,adult_price,'
            'child_price,best_season,image_paths',
        'is_active': 'eq.true',
        'order': 'is_featured.desc,created_at.asc',
      },
      'hotels': {
        'select': 'id,name,address,city,latitude,longitude,description,phone,'
            'website,price_per_night,rating_label,amenities,image_paths',
        'is_active': 'eq.true',
        'order': 'created_at.asc',
      },
    },
    (tables) => MapContent.fromJson(
      tags: tables[0],
      places: tables[1],
      hotels: tables[2],
      imageBase: '${SupabaseEnvConfig.url}/storage/v1/object/public/'
          'destination-images/',
    ),
    MapContent.bundled,
  );

  /// The reels feed.
  static final RemoteContent<List<Destination>> reels = RemoteContent._(
    'reels_v1',
    const {
      'reels': {
        'select': 'title,location,description,image_path,video_path,tags,'
            'facts,highlights,tips,ends_at',
        'order': 'sort_order.asc,created_at.asc',
      },
    },
    (tables) {
      final shown = {for (final r in reels.content.value) r.title: r};
      return [
        for (final row in tables[0])
          _keepTaps(
            Destination.fromJson(
              row as Map<String, dynamic>,
              mediaBase: '${SupabaseEnvConfig.url}/storage/v1/object/public/'
                  'reel-media/',
            ),
            shown[row['title']],
          ),
      ];
    },
    vizagReels,
  );

  /// Carries over what the traveller tapped on the version shown before.
  static Destination _keepTaps(Destination reel, Destination? old) => reel
    ..likes = old?.likes ?? 0
    ..liked = old?.liked ?? false
    ..addedToTrip = old?.addedToTrip ?? false;

  static const _minInterval = Duration(minutes: 1);

  Future<void>? _loading;
  DateTime? _loadedAt;
  bool _cacheRead = false;
  String? _shown;

  /// Skips the request if content was loaded in the last minute, unless [force].
  Future<void> refresh({bool force = false}) {
    if (!SupabaseEnvConfig.isConfigured) return Future.value();
    final loadedAt = _loadedAt;
    if (!force &&
        loadedAt != null &&
        DateTime.now().difference(loadedAt) < _minInterval) {
      return Future.value();
    }
    return _loading ??= _load().whenComplete(() => _loading = null);
  }

  Future<void> _load() async {
    if (!_cacheRead) {
      _cacheRead = true;
      try {
        final cached =
            (await SharedPreferences.getInstance()).getString(_cacheKey);
        if (cached != null) _show(cached);
      } catch (error) {
        debugPrint('Saved $_cacheKey could not be read: $error');
      }
    }
    try {
      final bodies = await Future.wait([
        for (final MapEntry(key: table, value: query) in _tables.entries)
          _fetch(table, query),
      ]);
      final body = '[${bodies.join(',')}]';
      if (!_show(body)) return;
      _loadedAt = DateTime.now();
      await (await SharedPreferences.getInstance()).setString(_cacheKey, body);
    } catch (error) {
      debugPrint('$_cacheKey could not be loaded: $error');
    }
  }

  Future<String> _fetch(String table, Map<String, String> query) async {
    final response = await http.get(
      Uri.parse('${SupabaseEnvConfig.url}/rest/v1/$table')
          .replace(queryParameters: query),
      headers: {'apikey': SupabaseEnvConfig.anonKey},
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('$table returned ${response.statusCode}');
    }
    return utf8.decode(response.bodyBytes);
  }

  bool _show(String body) {
    // Unchanged content is not shown again, so nothing on screen jumps.
    if (body == _shown) return true;
    final loaded = _parse((jsonDecode(body) as List).cast<List<dynamic>>());
    if (loaded == null) return false;
    _shown = body;
    content.value = loaded;
    return true;
  }
}
