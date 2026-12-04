import 'package:emugider/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('kısayol: Ayarlar açıkken Özet açılır ve satır odaklanır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final clock = FakeClock(DateTime(2026, 12, 4, 10));
    final state = await tester.runAsync(() => createTestState(clock));
    await tester.pumpWidget(EmuGiderApp(state: state!));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav:Ayarlar')));
    await tester.pumpAndSettle();
    expect(find.text('Görünüm'), findsOneWidget);

    state.requestEntryFocus();
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('quickEntryField')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);
    expect(find.text('Bugün toplam'), findsOneWidget);
  });

  testWidgets('kısayol: uygulama kapalıyken açılışta da satır odaklanır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final clock = FakeClock(DateTime(2026, 12, 4, 10));
    final state = await tester.runAsync(() => createTestState(clock));
    state!.requestEntryFocus();
    await tester.pumpWidget(EmuGiderApp(state: state));
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('quickEntryField')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);
    expect(state.pendingEntryFocus, isFalse);
  });
}
