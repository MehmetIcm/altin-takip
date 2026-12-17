/// Derleme zamanında `--dart-define` ile değiştirilebilen genel yapılandırma.
/// GitHub Actions varsayılan adresleri otomatik geçersiz kılar; yerel
/// derlemelerde de yayınlanmış gizlilik ve kullanım koşulları sayfaları açılır.
class AppConfig {
  static const String _pagesBase =
      'https://mehmeticm.github.io/altin-takip';

  static const String privacyUrl = String.fromEnvironment(
    'PRIVACY_URL',
    defaultValue: '$_pagesBase/gizlilik.html',
  );

  static const String termsUrl = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: '$_pagesBase/kullanim-kosullari.html',
  );

  static const String truncgilUrl = 'https://finance.truncgil.com/';
  static const String xausUrl = 'https://xaus.com/';
  static const String frankfurterUrl = 'https://frankfurter.dev/';
  static const String repoIssuesUrl =
      'https://github.com/MehmetIcm/altin-takip/issues';
}
