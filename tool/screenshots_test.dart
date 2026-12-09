// Ekran görüntüsü üretici (CI testi değildir):
//   flutter test tool/screenshots_test.dart
// Gerçek Nunito ve Material ikon fontlarıyla her ekranı build/screenshots/
// altına PNG olarak kaydeder.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:emugider/app/app.dart';
import 'package:emugider/app/app_state.dart';
import 'package:emugider/app/theme/appearance.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/helpers.dart';

Future<void> _loadFonts() async {
  final nunito = FontLoader('Nunito');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    nunito.addFont(
      Future.value(
        ByteData.sublistView(
          File('assets/fonts/Nunito-$w.ttf').readAsBytesSync(),
        ),
      ),
    );
  }
  await nunito.load();
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File(
            '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ).readAsBytesSync(),
        ),
      ),
    );
  await icons.load();
  // Alt menüdeki Cupertino ikonları (cihazda paket fontu kendiliğinden gelir).
  await (FontLoader('packages/cupertino_icons/CupertinoIcons')..addFont(
        rootBundle.load('packages/cupertino_icons/assets/CupertinoIcons.ttf'),
      ))
      .load();
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }
  await tester.pumpAndSettle();
}

Future<void> _shot(WidgetTester tester, String name) async {
  await _settle(tester);
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  File('build/screenshots/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!);
}

void main() {
  testWidgets('ekran görüntüleri', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 141, bottom: 102);
    addTearDown(tester.view.reset);
    await tester.runAsync(_loadFonts);

    // Açılış (veriler yüklenmeden önceki an).
    final splashState = (await tester.runAsync(
      () async => AppState(database: await openTestDatabase()),
    ))!;
    await tester.pumpWidget(
      RepaintBoundary(child: EmuGiderApp(state: splashState)),
    );
    await _shot(tester, '00_acilis');
    await tester.pumpWidget(const SizedBox());

    final clock = FakeClock(DateTime(2026, 11, 9, 9));
    final state = (await tester.runAsync(() => createTestState(clock)))!;
    await tester.runAsync(() async {
      final samples = <int, List<(String, int)>>{
        2: [('Ekmek', 40), ('Otobüs', 60), ('Öğle yemeği', 180)],
        3: [('Kahve', 90), ('Taksi', 250)],
        4: [('Market', 350), ('Otobüs', 60), ('Su', 30), ('Kahve', 120)],
        5: [('Öğle yemeği', 150), ('Kahve', 85)],
        6: [('Taksi', 200), ('Kahve', 85), ('Dolmuş', 40), ('Market', 1250)],
        7: [('Kira', 12500)],
      };
      for (final entry in samples.entries) {
        for (final (name, lira) in entry.value) {
          await state.add(
            name: name,
            amountKurus: lira * 100,
            at: DateTime(2026, 11, entry.key, 12),
          );
        }
      }
      await state.add(
        name: 'Market',
        amountKurus: 210000,
        at: DateTime(2026, 10, 20, 12),
      );
      await state.addFromText('taksi 250');
      await state.addFromText('cips 80');
      await state.addFromText('kahve 330');
      await state.addFavoriteFromText('sigara 125');
    });

    await tester.pumpWidget(RepaintBoundary(child: EmuGiderApp(state: state)));
    await _shot(tester, '01_ozet');

    await tester.tap(find.byKey(const Key('toggleAdded')));
    await _shot(tester, '01b_ozet_kapali');
    await tester.tap(find.byKey(const Key('favoriteOpen')));
    await _shot(tester, '01c_sik_kullanilan_ekle');
    await tester.tapAt(const Offset(195, 60));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('toggleAdded')));
    await _settle(tester);

    await tester.tap(find.byKey(const Key('addPastDay')));
    await _shot(tester, '02_gecmis_gune_ekle');
    await tester.tap(find.byTooltip('Geri'));
    await _settle(tester);

    await tester.tap(find.byKey(const ValueKey('nav:Geçmiş')));
    await _shot(tester, '03_gecmis');

    await tester.tap(find.text('6'));
    await _shot(tester, '04_gecmis_gun');

    await tester.drag(find.text('Kasım toplam'), const Offset(0, -900));
    await _shot(tester, '04b_gecmis_en_cok');

    await tester.tap(find.byKey(const ValueKey('nav:Ayarlar')));
    await _shot(tester, '05_ayarlar');

    await tester.tap(find.text('Harcamaları dışa aktar'));
    await _shot(tester, '05b_disa_aktar');
    await tester.tap(find.text('PDF'));
    await _shot(tester, '05c_rapor_ayi');
    await tester.tapAt(const Offset(195, 60));
    await _settle(tester);

    await tester.tap(find.text('Gizlilik Politikası'));
    await _shot(tester, '06_gizlilik');

    // Koyu görünüm.
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => state.setAppearance(Appearance.dark));
    await tester.pumpWidget(RepaintBoundary(child: EmuGiderApp(state: state)));
    await _shot(tester, 'dark_01_ozet');
    await tester.tap(find.byKey(const ValueKey('nav:Geçmiş')));
    await _shot(tester, 'dark_03_gecmis');
    await tester.tap(find.byKey(const ValueKey('nav:Ayarlar')));
    await _shot(tester, 'dark_05_ayarlar');
    await tester.tap(find.text('Harcamaları dışa aktar'));
    await _shot(tester, 'dark_05b_disa_aktar');
  });
}
