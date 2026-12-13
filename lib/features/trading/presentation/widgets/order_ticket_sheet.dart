import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/domain/entities/stock.dart';
import 'package:trade_app_task/core/market_data/presentation/providers/market_data_providers.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/core/utils/price_formatter.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_error.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_result.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';
import 'package:trade_app_task/features/trading/domain/entities/trading_account.dart';
import 'package:trade_app_task/features/trading/domain/services/order_rules.dart';
import 'package:trade_app_task/features/trading/presentation/providers/trading_providers.dart';
import 'package:trade_app_task/features/trading/presentation/screens/order_confirmation_screen.dart';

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
  OrderError? _submitError;
  bool _submitting = false;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  int? get _quantity => OrderRules.parseQuantity(_quantityController.text);

  void _onInputChanged() => setState(() => _submitError = null);

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _submitError = null;
    });

    final result = await ref.read(tradingAccountProvider.notifier).placeOrder(
          symbol: widget.symbol,
          side: _side,
          quantity: _quantity,
        );
    if (!mounted) return;

    switch (result) {
      case OrderPlaced(:final order, :final account):
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => OrderConfirmationScreen(
              order: order,
              balancePaise: account.balancePaise,
            ),
          ),
        );
      case OrderRejected(:final error):
        setState(() {
          _submitting = false;
          _submitError = error;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final stock = ref.watch(liveStockProvider(widget.symbol));
    final account = ref.watch(tradingAccountProvider);

    if (stock == null) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('Stock unavailable')),
      );
    }

    final quantity = _quantity;
    final orderValuePaise = quantity == null ? null : quantity * stock.pricePaise;
    final error = _submitError ??
        OrderRules.validate(
          account: account,
          symbol: widget.symbol,
          side: _side,
          quantity: quantity,
          pricePaise: stock.pricePaise,
        );
    final isBuy = _side == OrderSide.buy;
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
          _Header(stock: stock),
          const SizedBox(height: 16),
          SegmentedButton<OrderSide>(
            segments: const [
              ButtonSegment(value: OrderSide.buy, label: Text('Buy')),
              ButtonSegment(value: OrderSide.sell, label: Text('Sell')),
            ],
            selected: {_side},
            onSelectionChanged: (selection) {
              _side = selection.first;
              _onInputChanged();
            },
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('quantityField'),
            controller: _quantityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Quantity',
              border: const OutlineInputBorder(),
              errorText: error == null
                  ? null
                  : _errorMessage(error, account, orderValuePaise),
              errorMaxLines: 2,
            ),
            onChanged: (_) => _onInputChanged(),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Order value',
            value: orderValuePaise == null ? '—' : formatPaise(orderValuePaise),
          ),
          _InfoRow(
            label: isBuy ? 'Available balance' : 'Shares held',
            value: isBuy
                ? formatPaise(account.balancePaise)
                : '${account.heldQuantity(widget.symbol)}',
          ),
          const SizedBox(height: 4),
          Text(
            'Market order, executes at LTP on submit',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: isBuy ? AppColors.up : AppColors.down,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: error == null && !_submitting ? _submit : null,
            child: Text('${isBuy ? 'Buy' : 'Sell'} ${stock.symbol}'),
          ),
        ],
      ),
    );
  }

  String _errorMessage(
    OrderError error,
    TradingAccount account,
    int? orderValuePaise,
  ) {
    return switch (error) {
      OrderError.invalidQuantity => 'Enter a whole number greater than 0',
      OrderError.quantityTooLarge =>
        'Maximum ${OrderRules.maxQuantity} shares per order',
      OrderError.priceUnavailable => 'Price unavailable, please try again',
      OrderError.insufficientBalance =>
        'Insufficient balance. Required ${formatPaise(orderValuePaise ?? 0)}, '
            'available ${formatPaise(account.balancePaise)}',
      OrderError.insufficientHoldings =>
        'You hold only ${account.heldQuantity(widget.symbol)} shares',
    };
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.stock});

  final Stock stock;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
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
              key: const Key('ltp'),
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
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: AppColors.numeric),
        ],
      ),
    );
  }
}
