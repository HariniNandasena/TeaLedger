import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tea_ledger_mobile/features/collector/dashboard/widgets/dashboard_tea_price_card.dart';
import 'package:tea_ledger_mobile/features/collector/settlement/tea_price/tea_price_controller.dart';
import 'package:tea_ledger_mobile/features/collector/settlement/tea_price/tea_price_model.dart';
import 'package:tea_ledger_mobile/features/collector/settlement/tea_price/tea_price_repository.dart';

class _Repository extends Fake implements TeaPriceRepository {
  TeaPrice? price;
  bool fail = false;
  int reads = 0;

  @override
  Future<TeaPrice?> getCurrentPrice() async {
    reads++;
    if (fail) throw Exception('Load failed');
    return price;
  }
}

TeaPrice _price(double amount) => TeaPrice(
  id: 'price-1',
  collectorId: 'collector-1',
  year: 2026,
  month: 12,
  pricePerKg: amount,
  effectiveFrom: DateTime.utc(2026, 12),
  createdAt: DateTime.utc(2026, 12),
);

void main() {
  late _Repository repository;

  setUp(() => repository = _Repository());

  Future<void> pumpCard(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [teaPriceRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('en')],
          home: const Scaffold(body: DashboardTeaPriceCard()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows the current monthly price', (tester) async {
    repository.price = _price(245.5);
    await pumpCard(tester);

    expect(find.text('December 2026 · Tea price'), findsOneWidget);
    expect(find.text('Rs. 245.5 / kg'), findsOneWidget);
    expect(find.text('View & manage tea prices'), findsOneWidget);
  });

  testWidgets('shows when no price is set for the month', (tester) async {
    await pumpCard(tester);

    expect(find.text('No price set'), findsOneWidget);
  });

  testWidgets('shows an error and loads again on retry', (tester) async {
    repository.fail = true;
    await pumpCard(tester);

    expect(find.text('Unable to load price'), findsOneWidget);

    // It must wait for the collector instead of retrying on its own.
    await tester.pump(const Duration(seconds: 30));
    expect(repository.reads, 1);

    repository
      ..fail = false
      ..price = _price(250);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Rs. 250 / kg'), findsOneWidget);
  });
}
