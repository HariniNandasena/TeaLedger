import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../settlement/tea_price/tea_price_controller.dart';
import '../../settlement/tea_price/tea_price_model.dart';

final dashboardCurrentTeaPriceProvider = FutureProvider.autoDispose<TeaPrice?>(
  (ref) async {
    final repository = ref.watch(teaPriceRepositoryProvider);

    return repository.getCurrentPrice();
  },
  // Show the error and the Retry button straight away. Riverpod would
  // otherwise keep retrying behind the loading indicator.
  retry: (retryCount, error) => null,
);

class DashboardTeaPriceCard extends ConsumerWidget {
  const DashboardTeaPriceCard({super.key});

  static const _navy = Color(0xFF193358);

  static const _lightBlue = Color(0xFFCBD9EF);

  Future<void> _openTeaPrices(BuildContext context, WidgetRef ref) async {
    await context.push('/collector/settlement/tea-price');

    if (!context.mounted) return;

    // Retrieve the latest price when returning from the management screen.
    ref.invalidate(dashboardCurrentTeaPriceProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final priceState = ref.watch(dashboardCurrentTeaPriceProvider);

    final moneyFormat = NumberFormat('#,##0.##', 'en');

    final monthFormat = DateFormat('MMMM yyyy', 'en');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _navy,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Rs.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: priceState.when(
                  // Show the loading indicator again after pressing Retry.
                  skipLoadingOnRefresh: !priceState.hasError,

                  loading: () => const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly tea price',
                        style: TextStyle(color: _lightBlue, fontSize: 12),
                      ),

                      SizedBox(height: 8),

                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    ],
                  ),

                  error: (error, stackTrace) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Monthly tea price',
                        style: TextStyle(color: _lightBlue, fontSize: 12),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Unable to load price',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          ref.invalidate(dashboardCurrentTeaPriceProvider);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),

                  data: (price) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        price == null
                            ? 'Monthly tea price'
                            : '${monthFormat.format(price.monthDate)} · Tea price',
                        style: const TextStyle(color: _lightBlue, fontSize: 12),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        price == null
                            ? 'No price set'
                            : 'Rs. ${moneyFormat.format(price.pricePerKg)} / kg',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              IconButton(
                tooltip: 'Manage monthly tea prices',
                onPressed: () => _openTeaPrices(context, ref),
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => _openTeaPrices(context, ref),

            icon: const Icon(Icons.price_change_outlined, size: 20),

            label: const Text(
              'View & manage tea prices',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),

            style: OutlinedButton.styleFrom(
              foregroundColor: _navy,
              backgroundColor: Colors.white,
              side: const BorderSide(color: _navy),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
