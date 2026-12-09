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
6. **Apple tarafı:** App ID `com.emugider.emugider`, "EmuGider App Store" profili,
   App Store Connect'te "EmuGider: Gider Takibi" kaydı, TestFlight iç test grubu.

7. **03.12.2026:** iOS 1.0 (com.emugider.emugider) Apple incelemesini geçti ("Pending Developer
   Release"). 01.12'de yapılan `com.emugider.app` değişikliği **geri alındı** (kullanıcı kararı:
   onaylı uygulamayı korumak). Sürüm 1.0.1'e yükseltildi; veri sorumlusu / destek e-postası
   düzeltmesi 1.0.1 güncellemesiyle çıkacak.

8. **03.12.2026:** 1.0 yayına alındı (Release This Version). Alt menü EmuFit gibi cam kapsül
   oldu (`lib/app/navigation/app_nav_bar.dart`, Cupertino ikonlar). Mağaza görselleri yeni
   alt menüyle yeniden üretildi.

9. **04.12.2026 — 1.1.0 (`v1.1` dalı, henüz main'e birleştirilmedi):** koyu mod (Ayarlar >
   Görünüm), simgeden "Harcama ekle" kısayolu (`quick_actions`), 10. harcamadan sonra puanlama
   isteği + "Uygulamayı değerlendir" (`in_app_review`, App Store ID 6839507831). Renkler
   `AppPalette` tema eklentisinde; ekranlar `context.palette` / `context.text` kullanır.
   Yol haritası: 1.2 Plus altyapısı (49,99 TL tek seferlik) + bütçe, grafik, ay karşılaştırması,
   kategoriler; 1.3 tekrarlayan gider, kilit, arama, Excel; 1.4 fiş fotoğrafı, çoklu para birimi,
   yıl özeti, otomatik yedek, akıllı tutar; 1.5 ana ekran widget'ı.

## >>> KALDIĞIMIZ YER (03.12.2026) <<<
1. Codemagic: gidertakip → Start new build (main, iOS TestFlight) → 1.0.1 derlemesi.
2. TestFlight'tan telefona kur, yeni alt menüyü dene.
3. App Store Connect → Distribution → "+" ile **1.0.1** sürümü aç: yeni derlemeyi seç,
   "What's New" yaz (yeni alt menü, gizlilik metninde veri sorumlusu/iletişim),
   istenirse yeni görselleri `store_assets/appstore/` altından yükle → incelemeye gönder.
4. **1.0.1 yayına çıkınca:** `v1.1` dalını main'e birleştir (kullanıcı onayladı, 04.12.2026).
   1.1: koyu mod, simgeden "Harcama ekle", puanlama. Sonra Codemagic'te yeni derleme, telefonda
   kısayol (uygulama kapalıyken) ve "Sistem" görünümü denenecek.

## Bilinmesi gerekenler
- Paket kimliği `com.emugider.emugider` kalacak (derleme yüklendi, değişmez).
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
