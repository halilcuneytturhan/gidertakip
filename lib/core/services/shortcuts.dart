import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

/// Uygulama simgesine basılı tutunca çıkan kısayollar.
abstract class AppShortcuts {
  /// Kısayolları kurar; seçilen kısayolun türü [onAction]'a gelir.
  Future<void> init(void Function(String type) onAction);
}

/// Kısayol olmayan ortamlar (testler) için boş uygulama.
class NoShortcuts implements AppShortcuts {
  const NoShortcuts();

  @override
  Future<void> init(void Function(String type) onAction) async {}
}

/// iOS ve Android'in kendi kısayol sistemi.
class PlatformShortcuts implements AppShortcuts {
  static const String addExpense = 'add_expense';

  @override
  Future<void> init(void Function(String type) onAction) async {
    try {
      const actions = QuickActions();
      await actions.initialize(onAction);
      await actions.setShortcutItems(const [
        ShortcutItem(type: addExpense, localizedTitle: 'Harcama ekle'),
      ]);
    } catch (error) {
      debugPrint('Kısayollar kurulamadı: $error');
    }
  }
}
