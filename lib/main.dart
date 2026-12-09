import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'app/app_state.dart';
import 'core/services/app_database.dart';
import 'core/services/reminder_scheduler.dart';
import 'core/services/review_prompter.dart';
import 'core/services/shortcuts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerAssetLicenses();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final database = await AppDatabase.open();
  final reminders = LocalReminderScheduler();
  await reminders.initialize();
  final state = AppState(
    database: database,
    reminders: reminders,
    reviews: PlatformReviews(),
  );

  runApp(EmuGiderApp(state: state, showIntro: true));
  await state.load();
  // Simgeden "Harcama ekle": Özet açılır, klavye hazır gelir.
  await PlatformShortcuts().init((type) {
    if (type == PlatformShortcuts.addExpense) state.requestEntryFocus();
  });
}

/// Paketlerin lisansları Flutter tarafından otomatik eklenir; uygulamaya
/// gömülü yazı tipinin lisansı "Açık kaynak lisansları" sayfası için burada
/// kaydedilir.
void _registerAssetLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Nunito',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
}
