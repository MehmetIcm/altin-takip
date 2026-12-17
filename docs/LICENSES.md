# Lisanslar ve Üçüncü Taraf Bildirimleri

## Uygulama
© 2026 Altın Takip. Tüm hakları saklıdır. Ayrıntılar için kök dizindeki `LICENSE`
dosyasına bakın. Uygulama ikonu, web/mağaza görselleri ve arayüz tasarımı bu proje
için özgün olarak üretilmiştir (`tool/make_assets.py`, `assets/icon/`, `store/`).

## Doğrudan açık kaynak bağımlılıklar
Lisans metinleri uygulama içindeki **Ayarlar > Hakkında > Açık kaynak lisansları**
sayfasında (Flutter `showLicensePage`) listelenir. Özet:

| Paket | Kullanım | Lisans |
|---|---|---|
| Flutter SDK / `flutter_localizations` | UI, yerelleştirme | BSD-3-Clause |
| `flutter_riverpod` / `riverpod` | Durum yönetimi | MIT |
| `go_router` | Yönlendirme | BSD-3-Clause |
| `fl_chart` | Grafikler | MIT |
| `http` | HTTP istemcisi | BSD-3-Clause |
| `shared_preferences` | Yerel depolama | BSD-3-Clause |
| `url_launcher` | Harici bağlantılar | BSD-3-Clause |
| `intl` | Sayı/tarih biçimlendirme | BSD-3-Clause |
| `package_info_plus` | Sürüm bilgisi | BSD-3-Clause |

Geliştirme bağımlılıkları (uygulamaya dahil edilmez):
`flutter_lints` (BSD-3-Clause), `flutter_launcher_icons` (MIT), `image` (MIT, dolaylı).

Dolaylı bağımlılıkların tam listesi ve lisansları `pubspec.lock` ve uygulama içi lisans
sayfasından görülebilir; tamamı BSD/MIT/Apache-2.0 gibi izin verici lisanslardır ve
uygulamanın kapalı kaynak/"tüm hakları saklıdır" dağıtımıyla uyumludur. Yeni bir paket
eklendiğinde lisansı (özellikle GPL/AGPL gibi copyleft lisanslar) kontrol edilmeli ve
bu tablo güncellenmelidir.

## Varlıklar ve yazı tipleri
- Uygulama ikonu, PWA ikonları, mağaza görselleri `tool/make_assets.py` ile üretilir.
  Üretim sırasında geliştirici makinesindeki DejaVu yazı tipi kullanılır
  (DejaVu Fonts License / Bitstream Vera türevi izin verici lisans). Yazı tipi
  dosyaları uygulamaya paketlenmez; yalnızca raster görsel üretiminde kullanılır.
- Ekran görüntüleri (`assets/screenshots/`) uygulamanın kendi arayüzünden alınmıştır.
- Uygulamada üçüncü taraf font, ikon paketi veya stok görsel yoktur; Material ikonları
  Flutter SDK (BSD-3-Clause) ile gelir.

## Üçüncü taraf veri kaynakları
Veriler ilgili sağlayıcıların şartlarına tabidir; bu proje verileri sahiplenmez.
Kaynak atıfları ve doğrulama notları için `docs/DATA_PROVIDERS.md`, kullanıcıya
yönelik metinler için `web_extras/kullanim-kosullari.html` ve
`web_extras/gizlilik.html` dosyalarına bakın.
