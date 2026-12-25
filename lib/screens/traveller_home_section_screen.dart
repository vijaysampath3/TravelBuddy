import 'package:flutter/material.dart';

import '../models/home_content.dart';
import '../services/remote_content.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// Every item of one Home section, opened with "See all".
class TravellerHomeSectionScreen extends StatelessWidget {
  final String sectionKey;

  /// Cards per row.
  final int columns;
  final Widget Function(HomeItem item) cardBuilder;

  const TravellerHomeSectionScreen({
    super.key,
    required this.sectionKey,
    required this.cardBuilder,
    this.columns = 1,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<HomeContent>(
      valueListenable: RemoteContent.home.content,
      builder: (context, content, _) {
        final items = content.items(sectionKey);
        return Scaffold(
          backgroundColor: const Color(0xFFFAEEE2),
          appBar: AppBar(
            backgroundColor: const Color(0xFFFAEEE2),
            surfaceTintColor: Colors.transparent,
            foregroundColor: AppTheme.primaryOrange,
            centerTitle: true,
            title: Text(
              content.title(sectionKey),
              style: AppTypography.sectionTitle(),
            ),
          ),
          body: items.isEmpty
              ? Center(
                  child: Text(
                    'There is nothing here yet.',
                    style: AppTypography.body(color: AppTheme.slateText),
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: (items.length / columns).ceil(),
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, row) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var column = 0; column < columns; column++) ...[
                        if (column > 0) const SizedBox(width: 12),
                        Expanded(
                          child: row * columns + column < items.length
                              ? cardBuilder(items[row * columns + column])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }
}
