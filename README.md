# EmuGider

Yazdığın harcamaları gün gün toplayan sade bir gider takibi. "taksi 250",
"cips 80", "kahve 330" gibi tek satır yazıp **Ekle**'ye basarsın; uygulama
adı ve tutarı ayırır, bugünün toplamını gösterir. Geçmiş sekmesindeki
takvimde her günün altında o gün harcanan tutar yazar. Flutter ile iOS ve
Android için geliştirilmiştir; arayüz tamamen Türkçedir.

Hesap, sunucu ya da internet gerekmez: veriler yalnızca cihazdaki SQLite
veritabanında saklanır.

## Çalıştırma

```bash
flutter pub get
flutter run                      # bağlı cihaz / emülatör
flutter build apk --release      # Android APK
flutter build appbundle          # Google Play paketi
flutter build ios --release      # iOS (macOS + Xcode, imzalama gerekir)
```

Android Studio: proje klasörünü açın (Flutter ve Dart eklentileri kurulu
olmalı), `pubspec.yaml` üstündeki **Pub get**'e basın, cihaz seçip çalıştırın.

Geliştirme sürümü: Flutter 3.47.8 / Dart 3.13. `pubspec.yaml` Dart ≥ 3.9'a
izin verir.

Kalite kontrolleri:

```bash
flutter analyze
flutter test                                  # birim + widget testleri
flutter test tool/screenshots_test.dart       # ekran görüntüleri → build/screenshots/
```

## Özellikler

| Sekme | İçerik |
| --- | --- |
| **Özet** | Bugünün toplamı, "Ne harcadın?" satırı + Ekle, sık kullanılanlar (kullanıcının başlıktaki + ile ekledikleri, kalan yer son 60 günde en az iki kez yazılan ad + tutarla dolar; tek dokunuşla eklenir, kullanıcının eklediği çip basılı tutulunca çıkar), "Geçmiş günlere harcama ekle", bugün eklenenler (açılıp kapanır; dokun veya kalem → düzenle, sola kaydır → sil, Geri al) |
| **Geçmiş güne ekle** | Üstte takvim (varsayılan dün, gelecek günler kapalı), altta aynı giriş satırı; yazılan her satır seçili güne 12:00 saatiyle eklenir |
| **Geçmiş** | Ayın toplamı, Pazartesi ile başlayan takvim (her günün altında o günün tutarı), seçili günün harcamaları, ayda en çok harcanan 5 ad |
| **Ayarlar** | Seçilen dönemin raporunu ("Bugüne kadar" ya da bir ay; içinde bulunulan ayda ayın 1'i → bugün) PDF veya Word olarak, tüm harcamaları CSV olarak dışa aktar, CSV yedeğinden geri yükle (cihazda olan kayıtlar atlanır), akşam hatırlatıcısı (o gün harcama yazılmadıysa seçilen saatte tek bildirim; 14 gün ileriye planlanır), Gizlilik Politikası, Kullanım Koşulları, Hakkında, Tüm verileri sil, Görünüm (Sistem / Açık / Koyu), Uygulamayı değerlendir |

**Kısayol:** uygulama simgesine basılı tutunca "Harcama ekle" çıkar; Özet açılır,
klavye hazır gelir. **Puanlama:** 10. harcamadan sonra sistemin "Puan ver" penceresi
bir kez istenir.

### Tek satır giriş kuralları (`lib/core/utils/expense_parser.dart`)

- Satırdaki **son** sayı tutardır: `2 simit 30` → "2 simit", 30 TL.
- `85,50` / `85.50` ondalık; `1.250` / `1,250` binlik; `1.250,50` ikisi birden.
- `tl`, `₺`, `lira` atılır: `taksi 250tl`, `₺250 taksi`.
- Ad yoksa "Harcama" yazılır; ilk harf Türkçe kurala göre büyütülür (`ilaç` → `İlaç`).
- Tutar bulunamazsa kayıt yapılmaz, "Tutarı da yaz" uyarısı çıkar.

Tutarlar veritabanında kuruş cinsinden tam sayı olarak tutulur.

## Klasör yapısı

```
lib/
  main.dart                 açılış: veritabanı + AppState
  app/                      app, AppScope, AppState, tema, alt menü
  core/                     model, SQLite, ayrıştırıcı, para/tarih yardımcıları, ortak widget'lar
  features/today/           Özet sekmesi
  features/add_past/        Geçmiş güne ekleme ekranı
  features/legal/           Gizlilik / koşullar ekranı
  features/history/         Geçmiş sekmesi ve ay takvimi
  features/settings/        Ayarlar sekmesi
  features/shared/          giriş kartı, harcama listesi, düzenleme sayfası
test/                       ayrıştırıcı, veri katmanı ve akış testleri
tool/screenshots_test.dart  ekran görüntüsü üretici
tool/brand/                 ikon ve açılış görselleri üretici
tool/legal/                 barındırılan yasal sayfalar üretici
assets/legal/               gizlilik ve koşul metinleri (tek kaynak)
docs/legal/                 GitHub Pages için yasal sayfalar
```

## İkon ve açılış ekranı

Bildirim simgesi ve PDF raporundaki beyaz fiş işareti koddan çizilir:

```bash
python3 tool/brand/build_brand_assets.py   # Pillow gerekir
```

Uygulama ikonları ve açılış animasyonu EMU ailesinin ortak dilindedir
(EMU → yay → Gider). Koyu zemin ve ikon düzeni EmuFit / EmuEzan gibidir;
katmanlar EmuBoykot'un saydam katmanlarından üretilir, zemin rengi yerel
açılışla aynıdır:

```bash
python tool/brand/build_intro_layers.py ../emuboykot-main   # Pillow ve numpy gerekir
flutter test tool/intro_frames_test.dart             # kareler → build/intro_frames/
```

## Gizlilik politikası ve koşullar

Metinlerin tek kaynağı `assets/legal/*.md`. Uygulama içinde Ayarlar'dan
açılır; mağaza için barındırılan sayfalar aynı dosyalardan üretilir:

```bash
python3 tool/legal/build_legal_pages.py \
    --developer "Ad Soyad" --contact destek@ornek.com
```

`docs/legal/` klasörü GitHub Pages ile yayınlanabilir (Settings → Pages →
Branch: main, /docs). Gizlilik adresi:
`https://<kullanıcı>.github.io/gidertakip/legal/gizlilik.html`.

Mağaza derlemesinde uygulama içi metinlerdeki ad ve e-posta için:

```bash
flutter build appbundle \
    --dart-define=LEGAL_DEVELOPER_NAME="Ad Soyad" \
    --dart-define=LEGAL_CONTACT_EMAIL=destek@ornek.com
```

## Yayın imzası (Android)

`android/key.properties` dosyası (depoya eklenmez) varsa yayın paketi o
anahtarla imzalanır; yoksa yerel deneme için hata ayıklama anahtarı
kullanılır ve o paket Google Play'e yüklenemez:

```
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/yol/upload-keystore.jks
```

## iPad düzeni

Geniş ekranlarda arayüz ortada, en fazla 600 nokta genişliğinde bir sütunda
durur (`lib/core/widgets/max_width_frame.dart`). Ana iskelet, yasal belgeler
ve alt sayfalar bu sınıra uyar; telefonda değişiklik yoktur. iPhone yalnız
dikey çalışır; iPad'de dört yön açıktır (iPad çoklu görev şartı).

## Mağaza görselleri

`store_assets/` altında App Store (iPhone 6.9", 6.5", iPad 13" — 8'er görsel)
ve Google Play (8 telefon görseli, öne çıkan görsel, 512 simge) görselleri
ile TR + EN metinler bulunur. Üretim ve ayrıntılar: `store_assets/README.md`.

## iOS derleme ve TestFlight (Codemagic)

Mac gerekmez; `codemagic.yaml` içindeki `ios-testflight` akışı derler,
imzalar ve TestFlight'a yükler. EmuFit / EmuEzan ile aynı düzendir.

- Paket kimliği: `com.emugider.emugider` (App Store Connect'te bu kimlikle
  "EmuGider: Gider Takibi" olarak kayıtlı; değiştirilemez).
- Codemagic kişisel hesap: **Settings > Integrations** altında ortak
  "EmuFit ASC" anahtarı; **Settings > codemagic.yaml settings > Code signing
  identities** altında mevcut Apple Distribution sertifikası ve
  "EmuGider App Store" profili. Yeni sertifika oluşturulmaz (Apple 409 verir).
- Build numarası Codemagic sayacından (`$BUILD_NUMBER`), sürüm adı
  `pubspec.yaml`'dan gelir. Derlemeden önce testler çalışır.
- `ios/Runner/PrivacyInfo.xcprivacy` gizlilik manifesti ve Info.plist'te
  `ITSAppUsesNonExemptEncryption = false` vardır (şifreleme sorusu çıkmaz).
- `submit_to_testflight` dış beta incelemesine de gönderir; TestFlight'ta
  "Test Information" boşsa Codemagic derlemeyi sarı ("post-processing
  failed") gösterir ama yükleme başarılıdır. Kendi telefonunda denemek için
  TestFlight > Internal Testing'de uygulamaya özel grup yeterlidir.

İlk TestFlight derlemesi: 1.0.0 (3), 26 Kasım 2026, iç test grubunda.

## Henüz yapılmayanlar

- Ana ekran widget'ı
