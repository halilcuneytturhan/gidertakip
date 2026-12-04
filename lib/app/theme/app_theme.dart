import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_palette.dart';
import 'app_dimens.dart';
import 'app_text.dart';

abstract final class AppTheme {
  /// Durum ve gezinme çubuğu: koyu temada açık ikonlar.
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData light() => build(AppPalette.light, Brightness.light);

  static ThemeData dark() => build(AppPalette.dark, Brightness.dark);

  static ThemeData build(AppPalette p, Brightness brightness) {
    final t = AppTextStyles(p);
    final scheme = ColorScheme.fromSeed(
      brightness: brightness,
      seedColor: p.green,
      primary: p.green,
      onPrimary: p.onGreen,
      surface: p.background,
      onSurface: p.textPrimary,
      error: p.danger,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: AppDimens.pillRadius,
      borderSide: BorderSide(color: p.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      extensions: [p],
      colorScheme: scheme,
      fontFamily: AppText.fontFamily,
      scaffoldBackgroundColor: p.background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: overlayStyleFor(brightness),
        foregroundColor: p.textPrimary,
      ),
      textTheme: TextTheme(
        titleLarge: t.screenTitle,
        titleMedium: t.heading,
        bodyLarge: t.body,
        bodyMedium: t.body,
        bodySmall: t.small,
        labelLarge: t.button,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.fieldFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 15,
        ),
        hintStyle: t.body.copyWith(color: p.textTertiary),
        labelStyle: t.body,
        floatingLabelStyle: t.label.copyWith(color: p.green),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.green, width: 1.6),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.danger),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.danger, width: 1.6),
        ),
        errorStyle: t.small.copyWith(color: p.danger),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.green,
          foregroundColor: p.onGreen,
          minimumSize: const Size(AppDimens.minTouch, AppDimens.fieldHeight),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimens.pillRadius,
          ),
          textStyle: t.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.green,
          textStyle: t.subheading,
          minimumSize: const Size(AppDimens.minTouch, AppDimens.minTouch),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.background,
        showDragHandle: true,
        dragHandleColor: p.border,
        // iPad'de alt sayfalar da ana sütunla aynı genişlikte kalsın.
        constraints: BoxConstraints(maxWidth: 600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: t.heading,
        contentTextStyle: t.body,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.textPrimary,
        contentTextStyle: t.small.copyWith(color: Colors.white),
        actionTextColor: p.greenSoft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
