import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Merkezi yazı stilleri (Nunito, uygulamaya gömülü). Buradakiler renksiz
/// temeldir; ekranlar renkli halini `context.text` ile okur.
abstract final class AppText {
  static const String fontFamily = 'Nunito';

  /// Büyük tutar ("660 TL").
  static const TextStyle amount = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    height: 1.1,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 19,
    height: 1.2,
    fontWeight: FontWeight.w800,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 1.25,
    fontWeight: FontWeight.w800,
  );

  static const TextStyle subheading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle small = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w800,
  );
}

/// Etkin paletin renkleriyle yazı stilleri.
class AppTextStyles {
  const AppTextStyles(this.p);

  final AppPalette p;

  TextStyle get amount => AppText.amount.copyWith(color: p.onGreen);
  TextStyle get screenTitle =>
      AppText.screenTitle.copyWith(color: p.textPrimary);
  TextStyle get heading => AppText.heading.copyWith(color: p.textPrimary);
  TextStyle get subheading => AppText.subheading.copyWith(color: p.textPrimary);
  TextStyle get body => AppText.body.copyWith(color: p.textSecondary);
  TextStyle get bodyStrong => AppText.bodyStrong.copyWith(color: p.textPrimary);
  TextStyle get small => AppText.small.copyWith(color: p.textSecondary);
  TextStyle get label => AppText.label.copyWith(color: p.textSecondary);
  TextStyle get button => AppText.button.copyWith(color: p.onGreen);
}

extension TextX on BuildContext {
  AppTextStyles get text => AppTextStyles(palette);
}
