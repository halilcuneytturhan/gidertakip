# EMU dışa aktarma (PDF / Word / CSV) şablonu

Örnek uygulama: EmuGider, `lib/core/services/expense_export.dart`.
Bütün EMU uygulamalarındaki "Dışa aktar" kısmı bu şablona göre yapılır.

## Seçenekler
- Alt sayfada 3 biçim gösterilir: **PDF** ("Rapor, yazdırmaya uygun"), **Word** ("Rapor, Word ile
  açılır") ve **CSV (Excel)** ("Yedek için: tüm kayıtlar").
- Dosya adı `emu<ad>-<icerik>.<uzanti>` biçimindedir. Dosya paylaşım menüsüyle paylaşılır.
- Her şey cihazda üretilir; ağ kullanılmaz.

## PDF düzeni (paket: `pdf`)
- A4 sayfa, kenar boşlukları 40 / 36 / 40 / 32. `MultiPage` kullanılır, `maxPages: 5000`.
- Türkçe harfler için Nunito Regular ve Bold yazı tipleri gömülür.
- **Kapak bandı:** marka renginde, 8 köşe yuvarlak, 18 iç boşluk.
  - Solda 38×38 beyaz logo, ardından marka adı (19, kalın, beyaz) ve rapor adı (11, açık renk).
  - Sağda "Dönem" etiketi (9) ve altında dönem (10.5, kalın).
- **Özet kutuları:** 3 adet yan yana; aralarında 10 boşluk.
  - Açık marka renginde, 6 köşe yuvarlak, 12 iç boşluk.
  - Etiket 9 punto, gri. Değer 15 punto, kalın, marka renginde.
- **Bölüm başlığı:** 12 punto, kalın (örnek: "En çok harcananlar"). Altında ilk 5 kaydın tablosu.
- **Gruplu tablolar** (örnek: aylara göre):
  - Grup satırı marka renginde: başlık solda, toplam sağda, beyaz, 11 punto, kalın.
  - Altında açık renkte sütun başlığı satırı (9 punto, kalın, marka rengi). Bu satır her sayfada tekrar eder (`repeat: true`).
  - Satırlar zebra desenlidir (0xFFF6F5F2). Hücre boşluğu 5 / 8, yazı 10 punto.
  - Tutarlar sağa dayalıdır.
  - Yalnız alt çizgi ve satır arası çizgiler kullanılır (0xFFD9D6CE; kalınlık 0.6 ve 0.4).
- **Üst bilgi:** yalnız 2. sayfa ve sonrasında görünür. Solda "Marka · Rapor adı", sağda dönem; 9 punto, gri, altı çizgili.
- **Alt bilgi:** solda "Oluşturulma: 5 Aralık 2026", sağda "Sayfa x / y"; 8.5 punto, gri.
- Emoji ve sembol karakterleri temizlenir (`_pdfSafe`), yoksa PDF'te kutu olarak çıkar.

## Renkler (EmuGider; her uygulama kendi marka rengini koyar)
| Rol | Değer |
|---|---|
| Marka | 0xFF0F6B5C |
| Açık marka | 0xFFE3F0EC |
| Zebra | 0xFFF6F5F2 |
| Yazı | 0xFF1B1B1A |
| Gri | 0xFF5E5C57 |
| Çizgi | 0xFFD9D6CE |

## Word (.docx)
- Ek paket gerekmez: `archive` ile zip içine XML yazılır.
- İçerik PDF ile aynıdır: kapak bandı tablosu, 3 özet hücresi, ilk 5 tablosu ve gruplu tablolar.
- Yazı tipi Calibri. Başlık satırları her sayfada tekrar eder (`tblHeader`). Satırlar sayfa arasında bölünmez (`cantSplit`).
- Alt bilgide oluşturulma tarihi ve `PAGE` / `NUMPAGES` alanları bulunur.
- Yan yana iki tablonun arasına `_spacer` konur; yoksa Word tabloları birleştirir.

## Kod yapısı
- Hesaplar bir kez `_Report` sınıfında yapılır: toplam, adet, günlük ortalama, ilk 5 ve gruplar.
- PDF ve Word aynı `_Report` nesnesini kullanır, böylece iki dosyada da aynı sayılar çıkar.
- Testler: PDF baytları `%PDF` ile başlar, docx zip'inde `word/document.xml` bulunur, CSV başlık satırı kontrol edilir.
