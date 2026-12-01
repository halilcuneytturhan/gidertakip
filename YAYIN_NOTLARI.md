# EmuGider — Yayın ve devam notları

Son güncelleme: 26 Kasım 2026. Yeni bir oturumda "devam notlarını oku" denince
önce bu dosya okunur.

---

## 1. Şu anki durum

| Konu | Durum |
|---|---|
| Uygulama | Tamam (Özet, Geçmiş güne ekle, Geçmiş, Ayarlar, PDF/Word/CSV, hatırlatıcı) |
| iPad düzeni | Tamam: 600 noktalık ortalanmış sütun, iPad'de dört yön açık |
| İkon ve açılış ekranı | Tamam (EMU ailesi koyu düzen, "Gider" yazılı) |
| Gizlilik manifesti | Tamam: `ios/Runner/PrivacyInfo.xcprivacy` |
| Şifreleme beyanı | Tamam: Info.plist'te `ITSAppUsesNonExemptEncryption = false` |
| Mağaza görselleri | Tamam: `store_assets/` (App Store iPhone 6.9", 6.5", iPad 13"; Google Play) |
| Mağaza metinleri | Tamam: `store_assets/appstore_metinleri.md` (TR + EN; EN açıklama eksik) |
| Codemagic iOS | Tamam: `codemagic.yaml` → `ios-testflight` akışı |
| İlk TestFlight derlemesi | 1.0.0 (3), 26 Kasım 2026, iç test grubunda |
| Gizlilik metninde gerçek ad/e-posta | Tamam (30 Kasım 2026): Emrullah Memduhoğlu, m.oglu34@icloud.com |
| GitHub Pages (gizlilik adresi) | **Kontrol edilecek** (bkz. 2.2) |
| App Store'a inceleme gönderimi | **Yapılmadı** |
| Google Play | **Başlanmadı** (bkz. 5) |

### Sabit bilgiler

- Paket kimliği (iOS + Android): `com.emugider.app` (01.12.2026; App Store Connect'te yeni kayıt gerekir, bkz. DEVAM_NOTU)
- App Store Connect'teki ad: "EmuGider: Gider Takibi"
- Sürüm: `pubspec.yaml` → `version: 1.0.0+1` (iOS build numarası Codemagic'ten gelir)
- Codemagic App Store Connect anahtarı: "EmuFit ASC" (EMU uygulamalarının ortak anahtarı)
- Codemagic imzalama: mevcut Apple Distribution sertifikası + "EmuGider App Store"
  profili. **Yeni sertifika oluşturulmaz**, Apple 409 hatası verir.
- Mac yok; iOS derlemesi yalnızca Codemagic'te yapılır.

---

## 2. App Store'a göndermeden önce kapanacak açıklar

### 2.1 Veri sorumlusu adı ve destek e-postası (TAMAMLANDI)

Uygulamada `lib/features/legal/legal_config.dart` varsayılanı olarak ve
`docs/legal` sayfalarında yazılı; dart-define gerekmez. Değişirse aşağıdaki adımlar.

Şu an uygulamada ve web sayfasında "Veri sorumlusu EmuGider geliştiricisi'dir"
yazıyor, e-posta yok. KVKK'ya göre veri sorumlusunun açık kimliği şart; Apple
da gizlilik politikasında iletişim bilgisi bekliyor.

Gereken bilgi:
- Veri sorumlusu: ad soyad **veya** şirket unvanı
- Destek e-postası

Bilgi gelince yapılacaklar:
1. Web sayfalarını yeniden üret:
   ```bash
   python3 tool/legal/build_legal_pages.py --developer "AD SOYAD" --contact destek@ornek.com
   ```
2. `codemagic.yaml` → `IPA derle` adımına ekle:
   ```
   --dart-define=LEGAL_DEVELOPER_NAME="AD SOYAD" \
   --dart-define=LEGAL_CONTACT_EMAIL=destek@ornek.com
   ```
   (Gizli değil; doğrudan yaml'a yazılabilir ya da Codemagic ortam değişkeni yapılabilir.)
3. Commit + push → Codemagic'te yeni derleme (build numarası kendiliğinden artar).

### 2.2 GitHub Pages

Gizlilik adresi: https://halilcuneytturhan.github.io/gidertakip/legal/gizlilik.html
Destek adresi: https://halilcuneytturhan.github.io/gidertakip/legal/index.html

Açılmıyorsa: GitHub → depo → Settings → Pages → Source: "Deploy from a branch"
→ Branch: `main`, klasör: `/docs` → Save. Birkaç dakika içinde yayına girer.
(Bulut oturumundan bu siteye erişilemiyor; kontrolü telefondan yap.)

### 2.3 Ekran görüntüsü boyutu

Hangi iPhone boyutunun zorunlu olduğu Apple'ın sayfasından tam okunamadı.
App Store Connect hangisini isterse onu yükle:
- `store_assets/appstore/iphone_6.9/` (1290×2796)
- `store_assets/appstore/iphone_6.5/` (1284×2778)
- `store_assets/appstore/ipad_13/` (2064×2752) — iPad desteklendiği için zorunlu

---

## 3. App Store'a gönderme adımları

1. 2.1 ve 2.2'yi kapat, Codemagic'te yeni derleme al (`ios-testflight`).
2. Derleme TestFlight'a düşünce kendi telefonunda dene (Internal Testing grubu).
   - Codemagic derlemeyi sarı ("post-processing failed") gösterebilir; TestFlight
     "Test Information" boşsa olur, yükleme yine de başarılıdır.
3. App Store Connect → EmuGider → **App Information**:
   - Birincil kategori: Finans · İkincil: Verimlilik
   - Gizlilik politikası URL'si (2.2'deki adres)
   - Yaş derecelendirmesi: tüm sorular "Hayır/Yok" → 4+
4. **Pricing and Availability**: Ücretsiz, tüm ülkeler.
5. **App Privacy**: "Data Not Collected" (Veri toplanmıyor) → Publish.
6. **iOS App 1.0** sayfası (Türkçe):
   - Ekran görüntüleri (2.3)
   - Tanıtım metni, açıklama, anahtar kelimeler: `store_assets/appstore_metinleri.md`
   - Destek URL'si (2.2'deki index adresi)
   - Telif hakkı: `2026 Emrullah Memduhoğlu`
   - Build: TestFlight'taki son derlemeyi seç
7. **App Review Information**:
   - Sign-in required: **Hayır**
   - İletişim adı, telefon, e-posta
   - Notes: `store_assets/appstore_metinleri.md` → "App Review notu"
8. Sürüm yayını: "Manually release" (onaydan sonra sen yayınlarsın) önerilir.
9. **Add for Review** → **Submit to App Review**.
10. İnceleme genelde 1–3 gün. Ret gelirse mesajı bu oturuma yapıştır.

---

## 4. Mağaza metinleri (özet)

Tam metin: `store_assets/appstore_metinleri.md`. Görsel başlıkları: `store_assets/metinler.csv`.

| Alan | Türkçe | Sınır |
|---|---|---|
| Ad | EmuGider: Gider Takibi | 30 |
| Alt başlık | Yaz, ekle, günlük toplamı gör | 30 |
| Anahtar kelimeler | harcama,masraf,bütçe,cüzdan,para,günlük,takvim,hesap,defter,kasa,birikim,rapor,pdf,csv,not | 100 |

Eksik: İngilizce açıklamanın tam metni (arayüz yalnız Türkçe olduğu için
"The app interface is in Turkish." cümlesi eklenmeli). İngilizce sayfa
zorunlu değil; yalnız Türkçe ile de gönderilebilir.

---

## 5. Google Play (App Store'dan sonra)

Hazır olanlar: `store_assets/googleplay/` (8 telefon görseli 1440×2560, öne çıkan
görsel 1024×500, simge 512×512), Android ikon ve açılış ekranı, yalnız dikey,
`build.gradle.kts` içinde `key.properties` ile yayın imzası.

Yapılacaklar:
1. Upload keystore oluştur (bir kez; **kaybedilirse güncelleme yayınlanamaz**, yedekle):
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Codemagic → Code signing identities → Android keystores: yükle, referans adı `emugider_upload`.
3. `codemagic.yaml`'a `android-release` akışı ekle (AAB derler, `key.properties`'i
   Codemagic değişkenlerinden yazar, yasal ad/e-posta dart-define ile girer).
4. Play Console → Uygulama oluştur → paket `com.emugider.app`.
5. Uygulama içeriği formları:
   - Gizlilik politikası URL'si (2.2)
   - Data safety: veri toplanmıyor, paylaşılmıyor
   - Reklam: yok · Hedef kitle: 18+ (ya da 13+; çocuklara yönelik değil)
   - İçerik derecelendirmesi anketi
   - Finans uygulaması beyanı: "kişisel bütçe/gider takibi, kredi/yatırım yok"
6. Bildirim izni: Android 13+ çalışma anında istenir; `SCHEDULE_EXACT_ALARM`
   kullanılmıyor, Play'de ek beyan gerekmez.
7. Yeni kişisel geliştirici hesaplarında Play, üretime çıkmadan önce
   **kapalı testte 12 test kullanıcısı / 14 gün** şartı koyabilir. Hesap
   EmuFit/EmuEzan ile aynıysa ve şart daha önce karşılandıysa gerekmez.
8. AAB'yi önce Dahili test → (gerekirse Kapalı test) → Üretim'e yükle.

---

## 6. Sonraki sürümler için

- Sürüm adını `pubspec.yaml`'da artır (`1.0.1+1`); iOS build numarası Codemagic'ten gelir.
- Yasal metin değişirse: `assets/legal/*.md` → `tool/legal/build_legal_pages.py` → "Son güncelleme" tarihini değiştir.
- Görselleri yeniden üretme: `store_assets/README.md`.
- Planlanan: ana ekran widget'ı.

---

## 7. Kontrol listesi

- [x] Veri sorumlusu adı ve destek e-postası alındı (2.1)
- [x] `docs/legal` yeniden üretildi, uygulama varsayılanları güncellendi
- [ ] GitHub Pages açık, gizlilik adresi telefondan açılıyor (2.2)
- [ ] Yeni TestFlight derlemesi alındı ve telefonda denendi
- [ ] App Information, fiyat, App Privacy dolduruldu
- [ ] Ekran görüntüleri ve metinler yüklendi
- [ ] App Review bilgileri ve not girildi
- [ ] İncelemeye gönderildi
- [ ] Onaylandı ve yayınlandı
- [ ] Google Play: keystore, Codemagic Android akışı, Play Console formları, yükleme
