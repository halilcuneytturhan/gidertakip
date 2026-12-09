import 'package:emugider/app/theme/app_palette.dart';
import 'package:emugider/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('açık palet bugünkü renklerle aynı', () {
    expect(AppPalette.light.background, const Color(0xFFF6F5F2));
    expect(AppPalette.light.green, const Color(0xFF0F6B5C));
  });

  test('koyu palet koyu zeminli', () {
    expect(AppPalette.dark.background.computeLuminance(), lessThan(0.1));
    expect(AppPalette.dark.textPrimary.computeLuminance(), greaterThan(0.6));
  });

  test('lerp uçlarda paletleri verir', () {
    expect(AppPalette.light.lerp(AppPalette.dark, 0), AppPalette.light);
    expect(AppPalette.light.lerp(AppPalette.dark, 1), AppPalette.dark);
  });

  test('temalar paleti taşır', () {
    expect(AppTheme.light().extension<AppPalette>(), AppPalette.light);
    expect(AppTheme.dark().extension<AppPalette>(), AppPalette.dark);
    expect(AppTheme.dark().brightness, Brightness.dark);
  });

  test('bildirim şeridi her iki temada okunur', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final bar = theme.snackBarTheme;
      final bg = bar.backgroundColor!.computeLuminance();
      final fg = bar.contentTextStyle!.color!.computeLuminance();
      final ratio = (bg > fg
          ? (bg + 0.05) / (fg + 0.05)
          : (fg + 0.05) / (bg + 0.05));
      expect(ratio, greaterThan(4.5), reason: '${theme.brightness}');
    }
  });
}
