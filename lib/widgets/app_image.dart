import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows [path], which is a web address or the path of a bundled image. Web
/// images are kept on the phone, so they also show offline.
class AppImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  const AppImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (!path.startsWith('http')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _box(Icons.landscape_rounded),
      );
    }
    return CachedNetworkImage(
      imageUrl: path,
      width: width,
      height: height,
      fit: fit,
      // Wide enough for any phone, without decoding a huge upload in full.
      memCacheWidth: 1200,
      placeholder: (_, __) => _box(null),
      errorWidget: (_, __, ___) => _box(Icons.landscape_rounded),
    );
  }

  Widget _box(IconData? icon) => Container(
        width: width,
        height: height,
        color: AppTheme.iconBoxBg,
        alignment: Alignment.center,
        child: icon == null ? null : Icon(icon, color: AppTheme.primaryOrange),
      );
}
