# Google Play'e yayın rehberi

## Bir kez yapılacaklar
1. **Geliştirici hesabı:** play.google.com/console adresinden Google hesabınla kayıt ol (tek seferlik kayıt ücreti vardır; güncel tutarı ve kimlik doğrulama adımlarını Play Console gösterir).
2. **İmza anahtarı üret** (Mac Terminal). Java yoksa önce: `brew install --cask temurin@17`
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   Sorulan şifreleri bir yere **not et**. `upload-keystore.jks` dosyasını ve şifreleri güvenli bir yerde yedekle; GitHub'a **yükleme**.
3. **GitHub Secrets** (Depo > Settings > Secrets and variables > Actions > New repository secret):
   | Ad | Değer |
   |---|---|
   | `ANDROID_KEYSTORE_BASE64` | `base64 -i ~/upload-keystore.jks \| pbcopy` komutunun kopyaladığı metin |
   | `ANDROID_KEYSTORE_PASSWORD` | keystore şifresi |
   | `ANDROID_KEY_ALIAS` | `upload` |
   | `ANDROID_KEY_PASSWORD` | anahtar şifresi |
4. **Derle:** Actions > "Android (APK ve AAB)" > Run workflow. Bitince "altin-takip-android" çıktısını indir; içinde `app-release.aab` (Play için) ve `app-release.apk` (telefona kurmak için) var. Secret tanımlı değilse derleme debug anahtarıyla imzalanır (telefona kurulur, Play'e yüklenemez).
5. **Sürüm artırma:** `pubspec.yaml` içindeki `version: X.Y.Z+N` değerini artır (örn. `0.3.0+4` → `0.3.1+5`). Play'e yüklenen her AAB'de `+N` (versionCode) öncekinden büyük olmalıdır; CI artık bunu otomatik değiştirmez. Uygulama içindeki sürüm bilgisi `package_info_plus` ile bu değerden okunur.

## Play Console'da uygulama oluşturma
- Yeni uygulama: ad "Altın Takip", dil Türkçe, uygulama (oyun değil), ücretsiz.
- **Mağaza girişi:** `store/store_listing_tr.md` metinlerini, `store/play_icon_512.png` ve `store/feature_graphic_1024x500.png` dosyalarını kullan. En az 2 telefon ekran görüntüsü ekle (kendi uygulama ekranların; üçüncü taraf logo/ekran görüntüsü kullanma).
- **Gizlilik politikası URL'si:** `https://mehmeticm.github.io/altin-takip/gizlilik.html`
- **Kullanım koşulları URL'si (uygulama içi bağlantı):** `https://mehmeticm.github.io/altin-takip/kullanim-kosullari.html`
  Her iki sayfa da `main` dalına push sonrası GitHub Pages workflow'u ile yayımlanır. Yayınlamadan önce tarayıcıda 200 döndüğünü kontrol et.
- **Veri güvenliği formu (Data safety):**
  - Veri toplama: **Yok** (hesap, ad, e-posta, telefon, konum, kişi, ödeme, finansal bilgi, mesaj, fotoğraf, sağlık vb. toplanmaz; çökme günlüğü/analitik yok).
  - Veri paylaşımı: **Yok**.
  - Portföy, favori, alarm ve ayarlar cihazda (yerel depolama) kalır; sunucuya gönderilmez.
  - Veriler aktarımda şifrelenir (HTTPS; Android'de cleartext kapalı). Android yedeklemesi kapalıdır.
  - Veri silme: uygulama içinden portföy/alarm/önbellek silinebilir; uygulama kaldırılınca tüm yerel veriler silinir. Hesap olmadığı için hesap silme akışı yoktur.
  - Uygulama, fiyat verisi için kullanıcı cihazından doğrudan üçüncü taraf API'lere (Trunçgil Finans, XAUS, Frankfurter) istek yapar; bu sağlayıcılar her internet isteğinde olduğu gibi IP adresi ve temel istek bilgilerini görebilir. Bu durum Gizlilik Politikası'nda açıkça yazılıdır. Play Console'un güncel veri güvenliği tanımlarına göre "geçici işleme" istisnası vb. uygulanıp uygulanmayacağını form dolmadan önce Play Console yardım metniyle birlikte değerlendir; şüphede kalırsan ilgili veri türünü toplanmıyor/paylaşılmıyor olarak beyan etmeden önce güncel rehberi kontrol et.
  - Bağımsız güvenlik incelemesi yok; reklam yok; kullanıcı hesabı oluşturma yok.
- **Finansal özellikler beyanı:** Uygulama yalnızca bilgi amaçlı fiyat/grafik gösterir, cihazda portföy takibi ve hesaplama araçları sunar. Alım satım, emir iletme, ödeme, kredi, bankacılık, para transferi, kripto varlık hizmeti veya yatırım danışmanlığı sunmaz. Finansal ürün/hizmet sağlayıcısı değildir. Formda "finansal hizmet sunmuyor / yalnızca bilgilendirme" olarak işaretle ve uygulamadaki yatırım tavsiyesi olmadığı uyarısına atıf yap. Play Console ek soru sorarsa güncel "Financial services" politikasına göre yanıtla.
- **Reklamlar:** Uygulamada reklam yoktur ("Hayır").
- **İçerik derecelendirme:** Anketi dürüstçe doldur (şiddet, cinsellik, kumar, UGC, konum paylaşımı, reklam yok). Uygulama 18 yaş ve üzeri hedef kitleye uygun; hedef kitle seçiminde 18+ seç.
- **Uygulama erişimi:** Tüm içerik kullanıcı girişi olmadan erişilebilir; test hesabı gerekmez.
- **Uygulama imzalama:** Play App Signing'i kabul et (varsayılan).

## Test ve yayın
1. **Kapalı test** > yeni sürüm oluştur > `app-release.aab` dosyasını yükle.
2. **12 test kullanıcısı** ekle (Google Group veya e-posta listesi). Hepsi test bağlantısından katılıp uygulamayı yüklemeli ve **14 gün kesintisiz** kayıtlı kalmalı; kimse çıkmamalı (sayaç sıfırlanır). 12'den fazla kişi (örn. 15-20) eklemek güvenlidir.
3. 14 gün bitince Play Console'da **Üretim erişimi için başvur**, sonra üretim sürümü oluşturup aynı AAB'yi yayınla. Google'ın incelemesi birkaç gün sürebilir.

## Yayın öncesi kontrol listesi
- [ ] `flutter analyze` hatasız, `flutter test` tümü geçiyor.
- [ ] `pubspec.yaml` sürümü ve `+N` artırıldı.
- [ ] Gizlilik ve kullanım koşulları sayfaları canlıda açılıyor; uygulama içi bağlantılar doğru sayfaya gidiyor.
- [ ] Ayarlar > Hakkında bölümünde sürüm, veri kaynakları, lisanslar ve yasal bağlantılar görünüyor.
- [ ] Mağaza metni/görselleri güncel; yatırım tavsiyesi olmadığı ve veri kaynaklarıyla bağlantılı olunmadığı yazıyor.
- [ ] Play Console veri güvenliği ve finansal özellikler formları güncel.

## Veri kaynakları notu
Araştırma sonuçları ve hazır iletişim taslakları `docs/DATA_PROVIDERS.md` içindedir:
- **XAUS API'si** "Free for any use, attribution appreciated" diyor; ancak günlük geçmişin 24 Kasım 2026 öncesi kısmı (5 yıllık serinin ~%98'i) Yahoo Finance/COMEX kaynaklı ve Yahoo şartları ticari kullanımı sınırlıyor.
- **Trunçgil Finance** ücretsiz geliştirici planı 100K istek/ay sunuyor; ancak yazılı ticari kullanım şartı yayımlanmamış (`info@truncgil.com`).
- **Frankfurter** verisi merkez bankası referans kurları; ECB politikası atıfla ticari yeniden kullanıma izin veriyor.

Uygulama şu an ücretsiz ve reklamsız olduğu için risk düşük tutuldu. Reklam/abonelik/ücretli sürüm eklenmeden önce Trunçgil ve XAUS'tan yazılı teyit alın; XAUS onay vermezse günlük geçmişi `first_party_from` sonrasıyla sınırlayın veya lisanslı alternatif veri sağlayıcısına geçin.
