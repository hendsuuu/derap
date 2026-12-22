import 'package:material_ui/material_ui.dart';

/// Saira Condensed carries numbers and titles, Hanken Grotesk everything else.
abstract final class Type {
  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle figure(
    double size, {
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) => TextStyle(
    fontFamily: 'SairaCondensed',
    fontSize: size,
    fontWeight: weight,
    height: 1,
    color: color,
    fontFeatures: _tabular,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static TextStyle title(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color? color,
  }) => TextStyle(
    fontFamily: 'SairaCondensed',
    fontSize: size,
    fontWeight: weight,
    height: 1.05,
    color: color,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// [weight] drives the variable font's `wght` axis directly, so in-between
  /// weights such as 650 are available.
  static TextStyle body(
    double size, {
    double weight = 400,
    Color? color,
    double height = 1.4,
  }) => TextStyle(
    fontFamily: 'HankenGrotesk',
    fontSize: size,
    fontWeight: FontWeight((weight / 100).round() * 100),
    fontVariations: [FontVariation('wght', weight)],
    height: height,
    color: color,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static final section = body(17, weight: 650, height: 1.3);
  static final strong = body(15, weight: 600);
}
