# EmuGider devam notu

Son güncelleme: 30 Kasım 2026. Yeni oturumda önce bunu okuyun.

## Durum
- Dal: `main` (GitHub: halilcuneytturhan/gidertakip). Çalışma ağacı temiz.
- iOS 1.0.0 (3) TestFlight'ta, iç test grubunda; kullanıcı telefona kurdu, test ediyor.
- Android: `flutter build apk --debug` geçiyor; Play Console'a henüz bir şey yüklenmedi.

## Yapılanlar
1. **İkon ve açılış** (EMU ailesi, koyu zemin, "Gider" yazılı ikon). Araçlar: `tool/brand/`.
2. **iPad düzeni:** arayüz en fazla 600 nokta genişliğinde ortalanmış sütunda
   (`lib/core/widgets/max_width_frame.dart`; `main_shell.dart`, `legal_document_screen.dart`,
   alt sayfa teması). Telefon değişmedi.
3. **Mağaza görselleri** `store_assets/`: App Store iPhone 6.9" / 6.5" / iPad 13" (8'er),
   Google Play 8 telefon + öne çıkan görsel + 512 simge, TR+EN metinler (`metinler.csv`).
   Üretim: `tool/store/` (README: `store_assets/README.md`).
4. **PR #1** (ikon-uyumu) main'e birleştirildi.
5. **iOS / Codemagic:** `codemagic.yaml` (ios-testflight), `PrivacyInfo.xcprivacy`,
   `ITSAppUsesNonExemptEncryption=false`, iPhone yalnız dikey. Ayrıntı README'de
   "iOS derleme ve TestFlight" bölümünde.
6. **Apple tarafı (eski):** App ID `com.emugider.emugider`, "EmuGider App Store" profili,
   App Store Connect'te "EmuGider: Gider Takibi" kaydı, TestFlight iç test grubu.
7. **01.12.2026 — paket kimliği `com.emugider.app` yapıldı** (kullanıcı kararı, EMU kalıbı).
   iOS, Android (applicationId, namespace, MainActivity paketi), codemagic.yaml, README güncellendi.
   **Apple tarafı yeniden kurulmalı (kullanıcı):**
   - Apple Developer → Identifiers: `com.emugider.app` (gerekirse In-App Purchase)
   - Profiles: `com.emugider.app` için App Store profili → Codemagic'te Fetch profiles
   - App Store Connect: yeni uygulama kaydı. "EmuGider: Gider Takibi" adı eski kayıtta;
     eski kaydı sil ya da adını değiştir, sonra yeni kayıtta kullan. TestFlight derlemeleri
     ve test grubu taşınmaz; yeni kayıtta iç test grubu yeniden açılır.
   - Codemagic'te `APP_STORE_APPLE_ID` (varsa) yeni kaydın Apple Kimliği olmalı.

## Bilinmesi gerekenler
- Paket kimliği `com.emugider.app` (01.12.2026'dan beri; eski `com.emugider.emugider` kaydı kullanılmıyor).
  **Bundan sonraki tüm yeni EMU uygulamaları `com.emu<ad>.app` olmalı** (EmuFit, EmuEzan gibi);
  Apple'a kaydetmeden önce iOS, Android ve codemagic.yaml'da kontrol edin.
- Codemagic **kişisel hesap**: ayarlar soldaki **Settings** menüsünde ("Team settings" yok).
  Ortak anahtar "EmuFit ASC"; mevcut Apple Distribution sertifikası kullanılır, yenisi 409 verir.
- Codemagic derlemesi sarı ("post-processing failed") görünür: yükleme başarılı, sadece dış beta
  incelemesine gönderim düşüyor (TestFlight > Test Information boş). İç test için sorun değil.
- Apple uyarısı: Nisan 2027'den itibaren Xcode 27 / iOS 27 SDK şart; `xcode: latest` kendiliğinden geçer.
- Kullanıcı Apple/Codemagic adımlarını sıfırdan, ekranına göre adım adım anlatılmasını istiyor.

## Ayrıntılı notlar
- `YAYIN_NOTLARI.md`: App Store gönderim adımları, Google Play adımları, kontrol listesi.
- `store_assets/appstore_metinleri.md`: App Store Connect'e yapıştırılacak ad, alt başlık,
  tanıtım metni, açıklama, anahtar kelimeler (TR/EN), kategori, App Review notu.

## Açık kalan zorunlu iş
- Veri sorumlusu ve destek e-postası metinlere işlendi (30 Kasım 2026); yeni derleme gerekli.
- GitHub Pages'in açık olduğu (gizlilik adresi) telefondan kontrol edilmeli.

## Yapılacaklar
1. Telefondaki testten çıkan hataları düzeltmek, yeni Codemagic derlemesi almak.
2. App Store'a gönderim (Distribution sekmesi): açıklama/anahtar kelime (`store_assets/metinler.csv`),
   görseller, gizlilik politikası adresi (docs/legal GitHub Pages), yaş derecesi, App Privacy
   ("veri toplanmıyor"), derlemeyi seçip incelemeye göndermek.
3. İsteğe bağlı: TestFlight > Test Information doldurulursa Codemagic derlemesi yeşil olur.
4. Google Play: yayın anahtarı (`android/key.properties`), `flutter build appbundle`,
   Play Console kaydı ve görseller (`store_assets/googleplay/`).
5. Henüz yapılmayan özellik: ana ekran widget'ı.
