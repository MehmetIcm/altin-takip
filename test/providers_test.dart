import 'dart:convert';

import 'package:altin_takip/domain/entities/gold_product.dart';
import 'package:altin_takip/domain/entities/price_alert.dart';
import 'package:altin_takip/domain/entities/price_quote.dart';
import 'package:altin_takip/domain/entities/price_snapshot.dart';
import 'package:altin_takip/presentation/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

PriceSnapshot liveSnapshot(double sell) => PriceSnapshot(
      quotes: {
        GoldProduct.gram: PriceQuote(
          product: GoldProduct.gram,
          buy: sell - 10,
          sell: sell,
          asOf: DateTime.utc(2026, 12, 17),
          source: 'test',
        ),
      },
      fetchedAt: DateTime.utc(2026, 12, 17),
      status: DataStatus.live,
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProviderContainer> makeContainer() async {
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  group('Alarmlar', () {
    test('Tetiklenen fiyat alarmı yeniden etkinleştirilebilir', () async {
      final c = await makeContainer();
      final notifier = c.read(alertsProvider.notifier);
      notifier.add(PriceAlert(
        id: 'a1',
        product: GoldProduct.gram,
        type: AlertType.above,
        threshold: 7000,
        createdAt: DateTime.utc(2026, 12, 17),
      ));

      notifier.evaluate(liveSnapshot(7000));
      var a = c.read(alertsProvider).single;
      expect(a.active, isFalse);
      expect(a.triggeredPrice, 7000);

      notifier.reactivate('a1');
      a = c.read(alertsProvider).single;
      expect(a.active, isTrue);
      expect(a.triggeredAt, isNull);
      expect(a.triggeredPrice, isNull);
    });

    test('Yüzde alarmı yeniden etkinleştirilirken yeni başlangıç fiyatı alır', () async {
      final c = await makeContainer();
      final notifier = c.read(alertsProvider.notifier);
      notifier.add(PriceAlert(
        id: 'p1',
        product: GoldProduct.gram,
        type: AlertType.percentChange,
        threshold: 2,
        baseline: 6000,
        createdAt: DateTime.utc(2026, 12, 17),
      ));

      notifier.evaluate(liveSnapshot(6120));
      expect(c.read(alertsProvider).single.active, isFalse);

      notifier.reactivate('p1', baseline: 6500);
      final a = c.read(alertsProvider).single;
      expect(a.active, isTrue);
      expect(a.baseline, 6500);
    });

    test('Pasif alarm değişikliği cihazda saklanır', () async {
      final c = await makeContainer();
      final notifier = c.read(alertsProvider.notifier);
      notifier.add(PriceAlert(
        id: 'a2',
        product: GoldProduct.gram,
        type: AlertType.below,
        threshold: 6000,
        createdAt: DateTime.utc(2026, 12, 17),
      ));
      notifier.evaluate(liveSnapshot(5900));
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('alerts_v1')!;
      final decoded = jsonDecode(saved) as List;
      expect((decoded.single as Map)['active'], isFalse);
    });
  });

  group('Portföy', () {
    test('Varlık düzenlenebilir ve değişiklik kalıcıdır', () async {
      final c = await makeContainer();
      final notifier = c.read(portfolioProvider.notifier);
      notifier.add(GoldProduct.gram, 10, 5000);
      final id = c.read(portfolioProvider).single.id;

      notifier.update(id,
          product: GoldProduct.ceyrek, amount: 2.5, buyPrice: 10000);
      final item = c.read(portfolioProvider).single;
      expect(item.id, id);
      expect(item.product, GoldProduct.ceyrek);
      expect(item.amount, 2.5);
      expect(item.buyPrice, 10000);

      final prefs = await SharedPreferences.getInstance();
      final decoded = jsonDecode(prefs.getString('portfolio_v1')!) as List;
      expect((decoded.single as Map)['product'], 'ceyrek');
      expect((decoded.single as Map)['amount'], 2.5);
    });

    test('Olmayan kimlik güncellenince liste değişmez', () async {
      final c = await makeContainer();
      final notifier = c.read(portfolioProvider.notifier);
      notifier.add(GoldProduct.gram, 1, null);
      final before = c.read(portfolioProvider).single;
      notifier.update('yok',
          product: GoldProduct.gram, amount: 99, buyPrice: 1);
      expect(c.read(portfolioProvider).single.id, before.id);
      expect(c.read(portfolioProvider).single.amount, 1);
    });
  });
}
