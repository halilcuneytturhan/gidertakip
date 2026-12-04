import 'package:emugider/app/app.dart';
import 'package:emugider/app/app_state.dart';
import 'package:emugider/app/theme/appearance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('varsayılan Sistem; seçim yeniden açılışta korunur', () async {
    final clock = FakeClock(DateTime(2026, 12, 4, 10));
    final state = await createTestState(clock);
    expect(state.appearance, Appearance.system);

    await state.setAppearance(Appearance.dark);
    final reopened = AppState(database: state.database, clock: clock.call);
    await reopened.load();
    expect(reopened.appearance, Appearance.dark);
  });

  test('tema modu eşlemesi', () {
    expect(themeModeOf(Appearance.system), ThemeMode.system);
    expect(themeModeOf(Appearance.light), ThemeMode.light);
    expect(themeModeOf(Appearance.dark), ThemeMode.dark);
  });

  testWidgets('Ayarlar > Görünüm > Koyu temayı koyu yapar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final clock = FakeClock(DateTime(2026, 12, 4, 10));
    final state = await tester.runAsync(() => createTestState(clock));
    await tester.pumpWidget(EmuGiderApp(state: state!));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav:Ayarlar')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Görünüm'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Koyu'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(state.appearance, Appearance.dark);
  });
}
