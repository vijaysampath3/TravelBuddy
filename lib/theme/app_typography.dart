import 'package:flutter/material.dart';

import 'app_theme.dart';

/// The app's type system. Each style fixes its font family, size and weight;
/// call sites only choose a color and, where a layout needs it, line height or
/// letter spacing.
///
/// Poppins is wider than Lora, so its sizes are set slightly smaller.
abstract final class AppTypography {
  static const String headingFont = 'PlayfairDisplay';
  static const String contentFont = 'Lora';
  static const String interfaceFont = 'Poppins';

  // Playfair Display: headings and titles

  /// Screen titles and main destination titles.
  static TextStyle headingLarge({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _heading(24, FontWeight.w700, color, height, letterSpacing, fontStyle);

  /// Dashboard page headings and the brand name.
  static TextStyle headingMedium({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _heading(22, FontWeight.w700, color, height, letterSpacing, fontStyle);

  /// Section, sheet, dialog and app bar titles.
  static TextStyle sectionTitle({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _heading(20, FontWeight.w700, color, height, letterSpacing, fontStyle);

  /// AI recommendation titles.
  static TextStyle recommendationTitle({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _heading(17, FontWeight.w600, color, height, letterSpacing, fontStyle);

  /// Featured experience and important card titles.
  static TextStyle cardTitle({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _heading(15, FontWeight.w700, color, height, letterSpacing, fontStyle);

  /// Destination names and list item titles.
  static TextStyle itemTitle({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _heading(13, FontWeight.w600, color, height, letterSpacing, fontStyle);

  /// Destination names on compact cards.
  static TextStyle itemTitleSmall({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _heading(12, FontWeight.w600, color, height, letterSpacing, fontStyle);

  // Lora: content and prices

  /// Descriptions and travel information.
  static TextStyle body({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _content(13, FontWeight.w400, color, height, letterSpacing, fontStyle);

  /// Supporting descriptions.
  static TextStyle bodySmall({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _content(12, FontWeight.w400, color, height, letterSpacing, fontStyle);

  /// Card descriptions and subtitles.
  static TextStyle caption({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _content(11, FontWeight.w400, color, height, letterSpacing, fontStyle);

  /// Emphasized values in information sections.
  static TextStyle bodyEmphasis({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _content(12.5, FontWeight.w500, color, height, letterSpacing, fontStyle);

  /// Prices.
  static TextStyle price({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _content(17, FontWeight.w700, color, height, letterSpacing, fontStyle);

  /// Order totals.
  static TextStyle priceLarge({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _content(19, FontWeight.w700, color, height, letterSpacing, fontStyle);

  // Poppins: navigation and interactive elements

  /// Primary, full-width buttons.
  static TextStyle buttonLarge({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _interface(13, FontWeight.w600, color, height, letterSpacing, fontStyle);

  /// Buttons, tabs and tappable links.
  static TextStyle button({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _interface(12, FontWeight.w600, color, height, letterSpacing, fontStyle);

  /// Buttons inside cards and rows.
  static TextStyle buttonSmall({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _interface(11, FontWeight.w600, color, height, letterSpacing, fontStyle);

  /// Input fields, search bars, dropdowns and options.
  static TextStyle input({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _interface(12, FontWeight.w400, color, height, letterSpacing, fontStyle);

  /// Verification code digits.
  static TextStyle codeInput({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _interface(16, FontWeight.w600, color, height, letterSpacing, fontStyle);

  /// Form labels, categories, filters and statuses.
  static TextStyle label({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _interface(10, FontWeight.w500, color, height, letterSpacing, fontStyle);

  /// Badges and small metadata.
  static TextStyle labelSmall({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _interface(9, FontWeight.w500, color, height, letterSpacing, fontStyle);

  /// Bottom navigation labels.
  static TextStyle navigationLabel({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _interface(10, FontWeight.w500, color, height, letterSpacing, fontStyle);

  /// Snack bars and notification messages.
  static TextStyle notification({
    Color? color = AppTheme.darkNavy,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => _interface(12, FontWeight.w400, color, height, letterSpacing, fontStyle);

  /// Defaults for Material widgets and text without an explicit style.
  /// Colors are left to the theme so buttons and dialogs stay readable.
  static TextTheme get textTheme => TextTheme(
    displayLarge: headingLarge(color: null),
    displayMedium: headingLarge(color: null),
    displaySmall: headingLarge(color: null),
    headlineLarge: headingLarge(color: null),
    headlineMedium: headingMedium(color: null),
    headlineSmall: headingMedium(color: null),
    titleLarge: sectionTitle(color: null),
    titleMedium: cardTitle(color: null),
    titleSmall: itemTitle(color: null),
    bodyLarge: input(color: null),
    bodyMedium: body(color: null),
    bodySmall: caption(color: null),
    labelLarge: button(color: null),
    labelMedium: navigationLabel(color: null),
    labelSmall: label(color: null),
  );

  static TextStyle _heading(
    double fontSize,
    FontWeight fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  ) => TextStyle(
    fontFamily: headingFont,
    // Playfair's default digits are old-style and sit unevenly in titles.
    fontFeatures: const [FontFeature.liningFigures()],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    fontStyle: fontStyle,
  );

  static TextStyle _content(
    double fontSize,
    FontWeight fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  ) => TextStyle(
    fontFamily: contentFont,
    // Lora has no rupee sign, so prices borrow Playfair's.
    fontFamilyFallback: const ['RupeeSign'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    fontStyle: fontStyle,
  );

  static TextStyle _interface(
    double fontSize,
    FontWeight fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  ) => TextStyle(
    fontFamily: interfaceFont,
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    fontStyle: fontStyle,
  );
}
