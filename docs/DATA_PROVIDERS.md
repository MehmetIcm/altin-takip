# Veri Kaynakları, Şartlar ve Lisans Notları

Uygulama **API anahtarı, backend veya proxy gerektirmez**. Hiçbir sahte/rastgele
fiyat üretilmez; veri alınamazsa durum kullanıcıya açıkça gösterilir. İstekler
kullanıcının cihazından doğrudan sağlayıcılara gider; geliştiricinin sunucusu yoktur.

> Bu dosya hukuki görüş değildir; 17 Aralık 2026'da sağlayıcıların kendi yayınladığı
> şartların ve canlı API yanıtlarının özetidir. Bağlantılar ve şartlar değişebilir.

## Kullanılan kaynaklar (canlı doğrulama: 17 Aralık 2026)

| Amaç | Kaynak | Anahtar | Durum / not |
|---|---|---|---|
| TL altın/sarrafiye alış-satış, USD/EUR/GBP, gümüş | Trunçgil Finans `https://finance.truncgil.com/api/today.json` (v5, birincil); `https://finans.truncgil.com/v4/today.json` (v4, yedek) | Yok | İkisi de HTTP 200, CORS açık. Uygulama önce v5'i dener, hata olursa v4'e düşer; iki yanıt biçimi de ayrıştırılır |
| Ons altın spot, günlük geçmiş (5 yıl), gün içi | XAUS `https://xaus.com/api/v1/spot?compact=1`, `/history?compact=1`, `/intraday` | Yok | Canlı doğrulandı. API şartları: "Free for any use", atıf takdir edilir |
| Geçmiş USD/TRY | Frankfurter `https://api.frankfurter.dev/v2/rates?from=…&to=…&base=USD&quotes=TRY` | Yok | Canlı doğrulandı. Varsayılan uç nokta merkez bankası kurlarını harmanlar; hafta sonu/tatilde önceki değerle doldurulur |

## Sağlayıcı şartları — araştırma sonuçları

### 1. Trunçgil Finans (risk: orta — yazılı ticari lisans yayımlanmamış)
- Kaynaklar: `https://finance.truncgil.com/`, `https://finance.truncgil.com/docs`,
  `https://truncgil.com/urun-hizmet/truncgil-finance`,
  SwaggerHub `truncgiltechnology/truncgil-finance` 5.0.0, `info@truncgil.com`,
  +90 506 129 51 15.
- Ürün sayfasındaki fiyatlandırma: **Geliştirici Planı $0/ay, 100K API istek/ay,
  No-Auth, standart HTTP önbellekleme**; "Özel Kurumsal Plan" için iletişim.
- API dokümanı (`docs.openapi`) ve SwaggerHub tanımında **license / termsOfService
  alanı yok**. Sitedeki "Kullanım Koşulları" bağlantısı `#` (yayımlanmamış);
  yalnızca gizlilik politikası var (`https://truncgil.com/privacy-policy`).
- SwaggerHub açıklamasında yalnızca `/api/run-all-fetchs` için "2 istek / 30 sn"
  hız sınırı belirtilmiş; `/api/today.json` için ayrıca açık limit yazmıyor.
  Uygulama en sık 60 sn'de bir istek atar, bu nedenle limit riski düşüktür.
- Eski host `finans.truncgil.com/v4/today.json` düz JSON (`Update_Date` + ürünler)
  döndürmeye devam ediyor; resmi doküman artık yeni host
  `finance.truncgil.com/api/today.json` (v5, `Meta_Data` + `Rates`) gösteriyor.
  Kod her ikisini de destekliyor.
- **Sonuç:** Ücretsiz kullanım için açık bir yasak yok, ancak yazılı ticari
  kullanım izni/şartı da yok. Reklam/abonelik/ücretli sürüm öncesi
  `info@truncgil.com` adresinden yazılı teyit alınmalı (hazır metin aşağıda).

### 2. XAUS (API şartları uygun; risk: Yahoo kaynaklı günlük geçmiş)
- Kaynaklar: `https://xaus.com/api/`, `https://xaus.com/api/openapi.json`,
  `https://xaus.com/llms.txt`, `https://xaus.com/about/`,
  `https://xaus.com/contact/` (iletişim formu; e-posta adresi yayımlanmamış).
- **XAUS API lisansı:** OpenAPI `info.license`: *"Free to use, attribution
  appreciated"*; `llms.txt`: *"Free for any use. When quoting prices, attribution
  to xaus.com is appreciated."* API dokümanı ayrıca: *"When you show the data on
  a public page, please link to xaus.com as the source."* Uygulamada Ayarlar >
  Veri kaynakları bölümünde xaus.com bağlantısı ve atıf vardır.
- Adil kullanım: IP başına dakikada `/spot` 120, `/history` + `/chart` 20 istek;
  aşımda 429. `Cache-Control` sürelerine uyulmalı. Uygulama en sık 60 sn'de bir
  yeniler; gün içi 5 dk, günlük geçmiş 6 saat önbelleklenir.
- **Kritik bulgu — günlük geçmişin kaynağı:** `/api/v1/history` yanıtı
  `first_party_from: "2026-11-24"` alanı döndürüyor. 17 Aralık 2026'da 5 yıllık
  seride 1259 günün yalnızca **18'i** XAUS'un kendi kaydı; **1241 gün (%98,5)**
  `about/` sayfasına göre Yahoo Finance'teki COMEX altın vadeli işlem
  kapanışlarından geliyor (XAUS kaydı başlamadan önceki günler ve kaçırılan
  günler). Uygulamanın ons ve hesaplanmış gram geçmiş grafikleri bu seriyi kullanır.
- **Yahoo şartları:** `https://legal.yahoo.com/us/en/yahoo/terms/otos/index.html`
  otomatik veri toplamayı Yahoo'nun açık ön izni olmadan yasaklıyor; içerikten
  veritabanı/arşiv/mobil uygulama/veri akışı oluşturmayı ve ticari amaçla
  kullanmayı/ticari uygulamada kullanmayı önceden yazılı izne bağlıyor
  ("Unless otherwise expressly stated, you may not access or reuse the Services
  ... for any commercial purpose"; "commercial activity on non-commercial
  properties or apps ... without our prior written consent").
- **Değerlendirme:** Doğrudan eriştiğimiz servis XAUS'tur ve XAUS API'si
  "her türlü kullanım serbest" diyor; ancak XAUS'un Yahoo'dan türettiği eski
  günlük veriler için Yahoo'nun izni olduğu belgelenmiyor. Ücretsiz ve reklamsız
  uygulamada risk düşük/orta kabul edilebilir; ticari kullanımdan önce bu kısım
  netleştirilmelidir.
- **Alternatif / azaltma:**
  - XAUS'tan yazılı teyit isteyin (hazır metin aşağıda); XAUS "non-profit"
    bağımsız bir proje olduğunu belirtiyor.
  - XAUS geçmişini `first_party_from` sonrasıyla sınırlamak teknik olarak
    mümkündür (`history` yanıtındaki alan okunabilir) ancak bu durumda yalnızca
    son birkaç hafta kalır; haftalık/aylık/yıllık grafikler için yetersizdir.
  - Lisansı açık alternatif: **Gold-API** (`https://gold-api.com/terms`,
    `https://gold-api.com/faqs`, `https://gold-api.com/llms.txt`) — spot uç
    noktası anahtarsız ve ücretsiz (6 istek/sn); ticari kullanım açıkça serbest
    ("Commercial use of the API is always permitted, including use in web
    applications, mobile apps...") ve XAUS'un canlı spot kaynağı da Gold-API.
    Ancak `/history` ve `/ohlc` **API anahtarı** ister (ücretsiz planda toplam
    10 istek/saat; Premium $10/ay) ve doküman anahtarın istemci koduna
    konmamasını, sunucudan çağrılmasını söyler. Sunucusuz mevcut mimaride
    doğrudan kullanılamaz; küçük bir sunucusuz proxy (Cloudflare Worker vb.)
    eklenirse temiz lisanslı günlük geçmişe geçilebilir.
  - Diğer seçenekler: ticari lisanslı veri sağlayıcıları (GoldAPI.io,
    MetalpriceAPI, Metals-API, Twelve Data vb.; güncel şartlar ve ücretler
    sağlayıcıdan teyit edilmeli) veya haftalık/aylık grafikler için CC BY 4.0
    lisanslı World Bank Pink Sheet aylık altın fiyatları (günlük değildir).
    LBMA Gold Price yeniden dağıtımı için ICE/IBA lisansı gerekir; ücretsiz değildir.

### 3. Frankfurter (risk: düşük)
- Kaynaklar: `https://frankfurter.dev/license/`, `https://frankfurter.dev/providers/`,
  `https://frankfurter.dev/llms.txt`, `https://api.frankfurter.dev/v2/providers`.
- Frankfurter yazılımı MIT lisanslı; API anahtarsız, ücretsiz, kota yok.
- Veri sahipliği sağlayıcılarda; Frankfurter "veriyi satmıyor, kaynakların
  şartları geçerlidir" diyor. Varsayılan v2 uç noktası kurları harmanlar
  (resmi kurum yayını değildir). USD/TRY üretebilen kaynaklar arasında ECB,
  TCMB, BoE, BIS bulunur.
- ECB istatistik yeniden kullanım politikası
  (`https://www.ecb.europa.eu/stats/ecb_statistics/governance_and_quality_framework/html/usage_policy.en.html`):
  ticari/ticari olmayan her kullanım için ücretsiz; koşul kaynağın
  belirtilmesi (ör. "Source: ECB statistics.") ve istatistiğin değiştirilmeden
  kullanılması. Uygulama kaynak olarak Frankfurter'ı ve ECB dahil merkez
  bankalarını atıflandırıyor. En muhafazakâr seçenek gerekirse yalnızca ECB
  sağlayıcısını (`?providers=ecb`) kullanmak ve "Kaynak: ECB statistics" yazmaktır.
- **Sonuç:** Mevcut kullanım düşük riskli; reklam/abonelikte ek bir yazılı izin
  gerekmiyor, atıf korunmalı.

## Bilinçli sınırlamalar
- **Reşat / Hamit:** Trunçgil bu iki ürün için Ata altınla birebir aynı değeri döndürüyor; ayrı bir fiyat olarak doğrulanamadığı için **gösterilmez**.
- **Ons (TL kaynağında):** Trunçgil'de ons alış/satış 0 geliyor; ons XAUS'tan alınır (tek fiyat, USD).
- **24 Ayar:** "Has Altın (24 Ayar)" olarak gösterilir.
- **22 Ayar Altın:** Sağlayıcı yalnızca "22 Ayar Bilezik" fiyatı verir; işçilik verisi yoktur, uydurulmaz.
- **Günlük en yüksek/düşük:** Yalnızca ons için (XAUS). Diğerleri için kaynakta veri yok, gösterilmez.
- **Gram geçmiş grafiği:** Piyasa verisi değil, `ons × USD/TRY ÷ 31,1035` ile **hesaplanmış** seridir ve arayüzde öyle etiketlenir. Çeyrek, bilezik vb. için geçmiş grafik yoktur.
- **Ons günlük değişimi:** XAUS günlük kapanışına göre hesaplanır.
- **Trunçgil `Update_Date` alanı:** İstanbul saati kabul edilir (doğrulanmadı).

## Eklenmeyen veriler
- **Banka ve kuyumcu bazlı fiyatlar:** doviz.com, Bigpara gibi sitelerde görünüyor, ancak resmi/anahtarsız bir API doğrulanamadı. Site taraması kullanım şartlarını ihlal edebileceğinden eklenmedi.
- **Alışveriş sitelerinden en ucuz bilezik listesi:** Trendyol/Hepsiburada API'leri yalnızca satıcılara açık; Akakçe/Cimri'nin API'si yok. Bunun yerine uygulamada "İlan Kontrolü" aracı var: kullanıcı ilan fiyatını girer, uygulama güncel altın değerine göre farkı hesaplar.

## Ticari kullanım öncesi yapılacaklar (kontrol listesi)
1. **Trunçgil'e e-posta gönderin** (`info@truncgil.com`): mobil uygulamada ücretsiz
   katmanla ticari kullanım (reklam/abonelik) ve atıf şartını yazılı sorun.
2. **XAUS'a iletişim formundan yazın** (`https://xaus.com/contact/`): API'yi
   ticari bir uygulamada kullanacağınızı, özellikle `first_party_from` öncesi
   Yahoo Finance kaynaklı günlük geçmişi kullanmanın şartlarını ve atıf/link
   gereksinimini teyit edin; gerekirse yazılı izin veya alternatif tarih aralığı isteyin.
3. Onay gelmezse: XAUS günlük geçmişini `first_party_from` sonrasıyla sınırlayın
   veya Gold-API/ticari lisanslı sağlayıcı + sunucusuz proxy'ye geçin; Trunçgil
   için kurumsal plan/alternatif sağlayıcı değerlendirin.
4. Uygulama içi, gizlilik ve kullanım koşulları sayfalarındaki kaynak atıflarını
   ve "yatırım tavsiyesi değildir" metnini koruyun.

### Trunçgil için hazır e-posta taslağı
> Konu: Trunçgil Finance API — mobil uygulamada ticari kullanım izni
>
> Merhaba, "Altın Takip" adlı ücretsiz bir mobil/web uygulamasında Trunçgil
> Finance API'nin `/api/today.json` uç noktasını kullanıyorum (uygulama içinde ve
> mağaza metninde Trunçgil Finans kaynak olarak belirtiliyor; istekler doğrudan
> cihazdan geliyor). Uygulamayı ileride reklam veya abonelikle gelir modeline
> geçirmeyi planlıyorum. Geliştirici planı (100K istek/ay, No-Auth) kapsamında
> mobil uygulamada ticari kullanımın serbest olup olmadığını, atıf/bağlantı
> gereksinimi ve olası kullanım şartlarını yazılı olarak teyit eder misiniz?
> Teşekkürler.

### XAUS için hazır mesaj taslağı
> Subject: Commercial use of XAUS API and historical daily data source
>
> Hello, I maintain a free gold-tracking app that calls xaus.com/api/v1/spot,
> /history and /intraday directly from users' devices and credits xaus.com in
> the app. I plan to add ads/subscriptions later. Could you confirm in writing
> that commercial use of the API is permitted (with attribution/link as
> described) and clarify the licensing of the pre-`first_party_from` daily
> candles sourced from Yahoo Finance/COMEX? If those cannot be used
> commercially, what are your recommended options? Thank you.

## Kaynak değiştirmek
`lib/presentation/state/providers.dart` içindeki `repositoryProvider` listesine yeni bir
`QuoteProvider` eklenirse, birincil çökerse otomatik yedek olarak denenir. Yeni kaynak
eklendiğinde bu dosya, `web_extras/gizlilik.html`, `web_extras/kullanim-kosullari.html`
ve Ayarlar ekranındaki "Veri kaynakları" bölümü güncellenmelidir.
