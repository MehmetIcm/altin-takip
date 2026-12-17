import '../../core/errors/data_exception.dart';
import '../../core/network/json_client.dart';
import '../../domain/entities/chart_models.dart';
import '../../domain/providers/data_providers.dart';

/// Frankfurter (anahtarsız). Ücretsiz, ticari kullanıma açık referans kurları;
/// varsayılan v2 uç noktası merkez bankalarının günlük referans kurlarını
/// harmanlar. Yalnızca geçmiş USD/TRY serisi istenir.
/// Kaynaklar hafta sonu ve tatillerde kur yayımlamaz; boşluklar çağıran
/// tarafından bir önceki değerle doldurulur.
class FrankfurterProvider implements FxHistoryProvider {
  FrankfurterProvider(
      {JsonClient? client, String base = 'https://api.frankfurter.dev'})
      : _client = client ?? JsonClient(),
        _base = base;

  final JsonClient _client;
  final String _base;

  @override
  String get name => 'Frankfurter';

  static String _d(DateTime d) => d.toUtc().toIso8601String().substring(0, 10);

  @override
  Future<List<ChartPoint>> usdTryHistory(DateTime from, DateTime to) async =>
      parse(await _client.getJson(Uri.parse(
          '$_base/v2/rates?from=${_d(from)}&to=${_d(to)}&base=USD&quotes=TRY')));

  static List<ChartPoint> parse(dynamic json) {
    final out = <ChartPoint>[];

    // v2: [{"date":"2026-12-01","base":"USD","quote":"TRY","rate":50.82}, ...]
    if (json is List) {
      for (final e in json) {
        if (e is! Map) continue;
        final d = e['date'] is String
            ? DateTime.tryParse('${e['date']}T00:00:00Z')
            : null;
        final r = e['rate'];
        if (d != null && r is num && r > 0) {
          out.add(ChartPoint(d.toUtc(), r.toDouble()));
        }
      }
    } else if (json is Map && json['rates'] is Map) {
      // Eski v1 biçimi: {"rates":{"2026-10-02":{"TRY":49.1}}}
      (json['rates'] as Map).forEach((k, v) {
        final d = DateTime.tryParse('${k}T00:00:00Z');
        final r = v is Map ? v['TRY'] : null;
        if (d != null && r is num && r > 0) {
          out.add(ChartPoint(d.toUtc(), r.toDouble()));
        }
      });
    } else {
      throw const DataSourceException(DataErrorKind.invalidResponse);
    }

    if (out.isEmpty) throw const DataSourceException(DataErrorKind.empty);
    out.sort((a, b) => a.time.compareTo(b.time));
    return out;
  }
}
