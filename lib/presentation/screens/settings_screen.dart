import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../state/providers.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  Future<void> _openUrl(BuildContext context, String url) async {
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bağlantı açılamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final p = AppPalette.of(context);
    final n = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: PageContainer(
        maxWidth: 700,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            const SectionTitle('Görünüm'),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Tema', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.dark, label: Text('Koyu'), icon: Icon(Icons.dark_mode_outlined)),
                    ButtonSegment(value: ThemeMode.light, label: Text('Açık'), icon: Icon(Icons.light_mode_outlined)),
                    ButtonSegment(value: ThemeMode.system, label: Text('Sistem'), icon: Icon(Icons.brightness_auto_outlined)),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (x) => n.setThemeMode(x.first),
                ),
                const SizedBox(height: 16),
                const Text('Dil', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Türkçe (İngilizce desteği için altyapı hazır, henüz eklenmedi)',
                    style: TextStyle(color: p.muted, fontSize: 13)),
              ]),
            ),
            const SectionTitle('Veri ayarları'),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Yenileme sıklığı', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, children: [
                  for (final sec in const [60, 120, 300])
                    ChoiceChip(
                      label: Text(sec < 120 ? '1 dk' : '${sec ~/ 60} dk'),
                      selected: s.refreshSeconds == sec,
                      onSelected: (_) => n.setRefresh(sec),
                    ),
                ]),
                const SizedBox(height: 8),
                Text(
                  'Ücretsiz veri kaynağının istek limitleri nedeniyle en sık 1 dakikada bir yenilenir.',
                  style: TextStyle(color: p.muted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(repositoryProvider).clearCache();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(content: Text('Önbellek temizlendi.')));
                    }
                    await ref.read(snapshotProvider.notifier).refresh();
                  },
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('Önbelleği temizle'),
                ),
              ]),
            ),
            const SectionTitle('Bildirimler'),
            Panel(
              child: Text(
                'Fiyat alarmları şu an uygulama içinde, uygulama açıkken çalışır. '
                'Uygulama kapalıyken gönderilen anlık bildirimler (Android, iOS, Web) '
                'için sunucu altyapısı gerekir; mimari buna hazırdır ancak henüz eklenmedi.',
                style: TextStyle(color: p.muted, fontSize: 13),
              ),
            ),
            const SectionTitle('Gizlilik ve yasal'),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  'Portföy, favori ve alarm bilgileriniz yalnızca bu cihazda saklanır; '
                  'hiçbir sunucuya gönderilmez. Uygulama hesap veya kişisel veri istemez, '
                  'reklam ve analiz aracı içermez. Fiyat verisi için üçüncü taraf servislere '
                  'istek yapılır; bu servisler isteği yapan cihazın IP adresini görebilir.',
                  style: TextStyle(color: p.muted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  OutlinedButton.icon(
                    onPressed: () => _openUrl(context, AppConfig.privacyUrl),
                    icon: const Icon(Icons.privacy_tip_outlined),
                    label: const Text('Gizlilik Politikası'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _openUrl(context, AppConfig.termsUrl),
                    icon: const Icon(Icons.gavel_outlined),
                    label: const Text('Kullanım Koşulları'),
                  ),
                ]),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _openUrl(context, AppConfig.repoIssuesUrl),
                  icon: const Icon(Icons.support_agent_outlined),
                  label: const Text('Geri bildirim / iletişim'),
                ),
              ]),
            ),
            const SectionTitle('Hakkında'),
            FutureBuilder<PackageInfo>(
              future: _packageInfo,
              builder: (context, snapshot) {
                final info = snapshot.data;
                final version = info == null ? '' : ' ${info.version} (${info.buildNumber})';
                return Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Altın Takip$version',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(
                      'Fiyatlar bilgi amaçlıdır; alım satım teklifi veya yatırım tavsiyesi değildir. '
                      'Veriler gecikmeli, eksik veya hatalı olabilir. Kaynakların güncel verileri '
                      'için ilgili kurum ve piyasalara başvurun.\n\n${S.disclaimer}',
                      style: TextStyle(color: p.muted, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    const Text('Veri kaynakları', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    _SourceLink(
                      title: 'Trunçgil Finans',
                      detail: 'Türkiye altın, gümüş ve döviz alış/satış fiyatları '
                          '(Trunçgil Finans API)',
                      url: AppConfig.truncgilUrl,
                      onOpen: (u) => _openUrl(context, u),
                    ),
                    _SourceLink(
                      title: 'XAUS',
                      detail: 'Ons altın spot fiyatı, gün içi ve günlük geçmiş. '
                          'Günlük geçmişin 24 Kasım 2026 öncesi Yahoo Finance '
                          'COMEX vadeli işlem kapanışlarıdır.',
                      url: AppConfig.xausUrl,
                      onOpen: (u) => _openUrl(context, u),
                    ),
                    _SourceLink(
                      title: 'Frankfurter',
                      detail: 'ECB ve diğer merkez bankalarının referans kurlarından '
                          'derlenen geçmiş USD/TRY kurları',
                      url: AppConfig.frankfurterUrl,
                      onOpen: (u) => _openUrl(context, u),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gram altın geçmiş grafiği piyasa verisi değil, ons × USD/TRY ile hesaplanmış '
                      'göstergedir. Bu uygulama adı geçen veri sağlayıcılarıyla bağlantılı veya onlar '
                      'tarafından destekleniyor değildir; kaynak adları yalnızca atıf amacıyla anılır.',
                      style: TextStyle(color: p.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => showLicensePage(
                        context: context,
                        applicationName: S.appName,
                        applicationVersion: version.trim(),
                        applicationLegalese:
                            '© 2026 Altın Takip. Tüm hakları saklıdır.\n'
                            'Üçüncü taraf açık kaynak lisansları bu sayfada listelenir.',
                      ),
                      icon: const Icon(Icons.description_outlined),
                      label: const Text('Açık kaynak lisansları'),
                    ),
                    Text(
                      '© 2026 Altın Takip · Tüm hakları saklıdır.',
                      style: TextStyle(color: p.muted, fontSize: 12),
                    ),
                  ]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceLink extends StatelessWidget {
  const _SourceLink({
    required this.title,
    required this.detail,
    required this.url,
    required this.onOpen,
  });

  final String title;
  final String detail;
  final String url;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onOpen(url),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(detail, style: TextStyle(color: p.muted, fontSize: 12)),
            ]),
          ),
          Icon(Icons.open_in_new_rounded, size: 16, color: p.gold),
        ]),
      ),
    );
  }
}
