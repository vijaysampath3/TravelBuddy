import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Reel videos from the internet. Each is downloaded once and kept on the
/// phone, so watching it again uses no data.
class ReelVideos {
  ReelVideos._();

  static final _cache = CacheManager(
    Config(
      'reelVideos',
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 20,
    ),
  );

  static Future<File> file(String url) => _cache.getSingleFile(url);

  /// Downloads a video ahead of time, so it starts at once when swiped to.
  static Future<void> preload(String url) async {
    try {
      await file(url);
    } catch (error) {
      debugPrint('Reel video could not be preloaded: $error');
    }
  }
}
