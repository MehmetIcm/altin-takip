# Altın Takip

Türkiye'deki kullanıcılar için Flutter ile yazılmış altın takip uygulaması
(Android, iOS, Web, macOS, Windows, Linux). Gerçek veri, anahtarsız kaynaklar.
Yayın: https://play.google.com/store/apps/details?id=com.altintakip.altin_takip

## Çalıştırma (macOS)
```bash
cd altin-takip
bash kur_ve_calistir.sh      # platform klasörleri + paketler + analiz + test
flutter run -d macos
```

## Mimari
`UI (presentation) → GoldRepository → QuoteProvider/OnsProvider/FxHistoryProvider → dış API`
- `lib/core` tema, biçimleyiciler, ağ istemcisi, hatalar, yapılandırma
- `lib/domain` varlıklar, saf hesaplamalar (makas, kâr/zarar, alarm), sağlayıcı arayüzleri
- `lib/data` sağlayıcılar (Trunçgil, XAUS, Frankfurter), önbellek, repository
- `lib/presentation` Riverpod durumu, ekranlar, widget'lar
- `test/` ayrıştırıcı, repository, hesaplama ve provider (portföy/alarm) testleri

Veri kaynakları, lisans/atıf notları ve doğrulanması gerekenler: `docs/DATA_PROVIDERS.md`
Üçüncü taraf açık kaynak lisansları: `docs/LICENSES.md` (uygulama içinde de listelenir)

## Durum (v0.3)
Çalışır: ana ekran, piyasalar, grafikler (ons gerçek, gram hesaplanmış), ürün detayı,
favoriler, portföy + kâr/zarar (ekleme/düzenleme/silme), hesap makinesi, uygulama içi
alarmlar (tetiklenen alarmı yeniden etkinleştirme), ayarlar, açık kaynak lisans sayfası,
gizlilik ve kullanım koşulları bağlantıları, sürüm bilgisi (`package_info_plus`),
önbellek ve hata durumları, responsive navigasyon, Android uygulama ikonu, PWA manifesti.

Henüz yok: OS bildirimleri (uygulama kapalıyken alarm), İngilizce çeviri, widget testleri,
entegrasyon testi, portföy dışa/içe aktarma, web için sunucu tarafı proxy. Web platform
dosyaları (`web/`) ve `manifest.json` CI'da `flutter create` ile üretilir; ikonlar ve yasal
sayfalar `web_extras/` altından kopyalanır.

## Yayın (GitHub Pages)
`main` dalına her push, `.github/workflows/deploy.yml` ile web sürümünü derleyip yayınlar:
https://mehmeticm.github.io/altin-takip/ — gizlilik politikası `gizlilik.html`, kullanım
koşulları `kullanim-kosullari.html`. Depo ayarlarında Settings > Pages > Source:
"GitHub Actions" seçilmelidir.

## Android / Google Play
`.github/workflows/android.yml` APK ve AAB üretir (elle çalıştırılır; `flutter analyze` ve
`flutter test` çalıştırır). Ayrıntılar: `docs/PLAY_STORE.md`. Mağaza metni ve görseller:
`store/`. Gizlilik/kullanım koşulları sayfaları `web_extras/` altında (Pages ile yayınlanır).

## Lisans
© 2026 Altın Takip. Tüm hakları saklıdır. Ayrıntılar: `LICENSE` ve `docs/LICENSES.md`.
Veri sağlayıcıların verileri ilgili sağlayıcıların şartlarına tabidir.
