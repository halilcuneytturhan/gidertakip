import 'package:flutter/material.dart';

/// Ayarlar > Görünüm seçimi.
enum Appearance {
  system('Sistem'),
  light('Açık'),
  dark('Koyu');

  const Appearance(this.label);

  final String label;

  static Appearance parse(String? value) => Appearance.values.firstWhere(
    (a) => a.name == value,
    orElse: () => Appearance.system,
  );
}

ThemeMode themeModeOf(Appearance appearance) => switch (appearance) {
  Appearance.system => ThemeMode.system,
  Appearance.light => ThemeMode.light,
  Appearance.dark => ThemeMode.dark,
};
