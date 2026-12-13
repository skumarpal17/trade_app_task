import 'package:flutter/material.dart';
import 'package:trade_app_task/core/market_data/domain/entities/stock.dart';
import 'package:trade_app_task/core/market_data/presentation/widgets/price_flash.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/core/utils/price_formatter.dart';

class StockTile extends StatelessWidget {
  const StockTile({super.key, required this.stock, this.leading, this.onTap});

  final Stock stock;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final change = stock.changePaise;
    final color = AppColors.forChange(change);

    return ListTile(
      onTap: onTap,
      leading: leading,
      title: Text(
        stock.symbol,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(stock.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: PriceFlash(
        value: stock.pricePaise,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatPaise(stock.pricePaise),
                style: AppColors.numeric.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                '${formatPaise(change, signed: true)} '
                '(${formatPercent(stock.changePercent)})',
                style: AppColors.numeric.copyWith(color: color, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
