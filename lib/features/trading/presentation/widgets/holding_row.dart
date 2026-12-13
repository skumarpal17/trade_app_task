import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/presentation/widgets/price_flash.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/core/utils/price_formatter.dart';
import 'package:trade_app_task/features/trading/presentation/providers/holdings_providers.dart';

class HoldingRow extends ConsumerWidget {
  const HoldingRow({super.key, required this.symbol, required this.onTap});

  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ref.watch(holdingsViewProvider.select((v) => v.rowFor(symbol)));
    if (row == null) return const SizedBox.shrink();

    final profitLoss = row.profitLossPaise;
    final pnlColor = AppColors.forChange(profitLoss);
    final small = AppColors.numeric.copyWith(fontSize: 12);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.symbol,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Qty ${row.quantity} · Avg ${formatPaise(row.averagePricePaise)}',
                    style: small,
                  ),
                  const SizedBox(height: 2),
                  PriceFlash(
                    value: row.ltpPaise,
                    child: Text('LTP ${formatPaise(row.ltpPaise)}', style: small),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatPaise(row.currentValuePaise),
                  style: AppColors.numeric.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  formatPaise(profitLoss, signed: true),
                  style: small.copyWith(color: pnlColor),
                ),
                Text(
                  formatPercent(row.profitLossPercent),
                  style: small.copyWith(color: pnlColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
