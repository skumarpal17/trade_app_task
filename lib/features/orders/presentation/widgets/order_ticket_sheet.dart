import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/presentation/providers/market_data_providers.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/core/utils/price_formatter.dart';
import 'package:trade_app_task/features/orders/domain/entities/order_side.dart';

Future<void> showOrderTicket(
  BuildContext context, {
  required String symbol,
  OrderSide side = OrderSide.buy,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => OrderTicketSheet(symbol: symbol, initialSide: side),
  );
}

class OrderTicketSheet extends ConsumerStatefulWidget {
  const OrderTicketSheet({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
  });

  final String symbol;
  final OrderSide initialSide;

  @override
  ConsumerState<OrderTicketSheet> createState() => _OrderTicketSheetState();
}

class _OrderTicketSheetState extends ConsumerState<OrderTicketSheet> {
  late OrderSide _side = widget.initialSide;
  final _quantityController = TextEditingController(text: '1');

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  int get _quantity => int.tryParse(_quantityController.text) ?? 0;

  void _submit(int pricePaise) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${_side.name.toUpperCase()} $_quantity ${widget.symbol} '
          '@ ${formatPaise(pricePaise)}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stock = ref.watch(liveStockProvider(widget.symbol));
    if (stock == null) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('Stock unavailable')),
      );
    }

    final sideColor = _side == OrderSide.buy ? AppColors.up : AppColors.down;
    final quantity = _quantity;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stock.symbol, style: textTheme.titleLarge),
                    Text(stock.name, style: textTheme.bodySmall),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatPaise(stock.pricePaise),
                    style: AppColors.numeric.merge(textTheme.titleMedium),
                  ),
                  Text(
                    formatPercent(stock.changePercent),
                    style: AppColors.numeric.copyWith(
                      color: AppColors.forChange(stock.changePaise),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<OrderSide>(
            segments: const [
              ButtonSegment(value: OrderSide.buy, label: Text('Buy')),
              ButtonSegment(value: OrderSide.sell, label: Text('Sell')),
            ],
            selected: {_side},
            onSelectionChanged: (selection) =>
                setState(() => _side = selection.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Quantity',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Text(
            'Est. value: ${formatPaise(stock.pricePaise * quantity)} (market price)',
            style: AppColors.numeric.merge(textTheme.bodyMedium),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: sideColor,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: quantity > 0 ? () => _submit(stock.pricePaise) : null,
            child: Text('${_side == OrderSide.buy ? 'Buy' : 'Sell'} ${stock.symbol}'),
          ),
        ],
      ),
    );
  }
}
