import 'package:flutter/material.dart';

class AppTheme {
  // Brand Colors - Warm Sunset / Peach-Orange Color Grading
  static const Color creamBg = Color(0xFFF7ECE1);
  static const Color offWhite = Color(0xFFFAF2EA);
  static const Color darkNavy = Color(0xFF162544);
  static const Color darkBlue = Color(0xFF1E293B);
  static const Color primaryOrange = Color(0xFFFF5E36);
  static const Color primaryRed = Color(0xFFE53935);
  static const Color slateText = Color(0xFF6B7280);
  static const Color lightSlate = Color(0xFF9CA3AF);
  static const Color softBorder = Color(0xFFEEDCCA);
  static const Color inputBg = Color(0xFFFFF7EF);
  static const Color iconBoxBg = Color(0xFFFFEADB);
  static const Color iconOrange = Color(0xFFFF5E36);
  static const Color successGreen = Color(0xFF10B981);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF5E36), Color(0xFFE53935)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient warmHeaderGradient = LinearGradient(
    colors: [Color(0xFFFFFAF5), Color(0xFFFDF3EB)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Typography
  //
  // Every text style in the app is one of the roles below. The role fixes the
  // font and weight; a requested size is kept inside the role's range.
  static const String displayFont = 'PlayfairDisplay';
  static const String textFont = 'Lora';

  /// Main destination and screen titles. Playfair Display, 23–25.
  static TextStyle destinationTitle({
    double fontSize = 24,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _display(
    fontSize.clamp(23, 25).toDouble(),
    FontWeight.w700,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  /// Section, sheet, dialog and app bar headings. Playfair Display, 20–22.
  static TextStyle sectionHeading({
    double fontSize = 20,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _display(
    fontSize.clamp(20, 22).toDouble(),
    FontWeight.w700,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  /// Featured card titles. Playfair Display, 15–16.
  static TextStyle cardTitle({
    double fontSize = 15,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _display(
    fontSize.clamp(15, 16).toDouble(),
    FontWeight.w700,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  /// Trending destination names and other compact item titles. Playfair Display, 12–13.
  static TextStyle destinationName({
    double fontSize = 13,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _display(
    fontSize.clamp(12, 13).toDouble(),
    FontWeight.w700,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  /// AI recommendation titles. Playfair Display, 16–18.
  static TextStyle aiTitle({
    double fontSize = 17,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _display(
    fontSize.clamp(16, 18).toDouble(),
    FontWeight.w600,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  /// Descriptions, messages and form input. Lora, 11–13.
  static TextStyle body({
    double fontSize = 13,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _text(
    fontSize.clamp(11, 13).toDouble(),
    FontWeight.w400,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  /// Category labels, tags, field labels and metadata. Lora, 9–11.
  static TextStyle label({
    double fontSize = 11,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _text(
    fontSize.clamp(9, 11).toDouble(),
    FontWeight.w500,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  /// Price text. Lora, 17–19.
  static TextStyle price({
    double fontSize = 17,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _text(
    fontSize.clamp(17, 19).toDouble(),
    FontWeight.w700,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  /// Bottom navigation labels. Lora, 10–11.
  static TextStyle navLabel({
    double fontSize = 10.5,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _text(
    fontSize.clamp(10, 11).toDouble(),
    FontWeight.w500,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  /// Buttons and tappable links. Lora, 12–14.
  static TextStyle button({
    double fontSize = 13,
    Color? color = darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _text(
    fontSize.clamp(12, 14).toDouble(),
    FontWeight.w600,
    color,
    height,
    letterSpacing,
    fontStyle,
  );

  static TextStyle _display(
    double fontSize,
    FontWeight fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  ) => TextStyle(
    fontFamily: displayFont,
    // Playfair's default digits are old-style and sit unevenly in titles.
    fontFeatures: const [FontFeature.liningFigures()],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    fontStyle: fontStyle,
  );

  static TextStyle _text(
    double fontSize,
    FontWeight fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  ) => TextStyle(
    fontFamily: textFont,
    // Lora has no rupee sign, so prices borrow it from a one-glyph font.
    fontFamilyFallback: const ['RupeeSign'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    fontStyle: fontStyle,
  );

  /// Defaults for Material widgets and any text without an explicit style.
  /// Colors are left to the theme so buttons and snack bars stay readable.
  static TextTheme get textTheme => TextTheme(
    displayLarge: destinationTitle(fontSize: 25, color: null),
    displayMedium: destinationTitle(fontSize: 25, color: null),
    displaySmall: destinationTitle(color: null),
    headlineLarge: destinationTitle(color: null),
    headlineMedium: destinationTitle(fontSize: 23, color: null),
    headlineSmall: sectionHeading(fontSize: 22, color: null),
    titleLarge: sectionHeading(color: null),
    titleMedium: cardTitle(fontSize: 16, color: null),
    titleSmall: cardTitle(color: null),
    bodyLarge: body(color: null),
    bodyMedium: body(color: null),
    bodySmall: body(fontSize: 11, color: null),
    labelLarge: button(color: null),
    labelMedium: navLabel(color: null),
    labelSmall: label(color: null),
  );

  // Common Card Box Decoration
  static BoxDecoration cardDecoration({
    Color color = offWhite,
    BorderRadius? borderRadius,
    Color borderColor = softBorder,
    double borderWidth = 1.0,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: borderRadius ?? BorderRadius.circular(20),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow:
          shadows ??
          [
            BoxShadow(
              color: const Color(0xFFDC9566).withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
    );
  }
}
