import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/presentation/providers/market_data_providers.dart';
import 'package:trade_app_task/features/trading/domain/entities/holding_valuation.dart';
import 'package:trade_app_task/features/trading/domain/entities/holdings_sort.dart';
import 'package:trade_app_task/features/trading/domain/entities/portfolio_summary.dart';
import 'package:trade_app_task/features/trading/domain/services/portfolio_valuation.dart';
import 'package:trade_app_task/features/trading/presentation/providers/trading_providers.dart';

final holdingsSortProvider = NotifierProvider<HoldingsSortNotifier, HoldingsSort>(
  HoldingsSortNotifier.new,
);

class HoldingsSortNotifier extends Notifier<HoldingsSort> {
  @override
  HoldingsSort build() => HoldingsSort.initial;

  void sortBy(HoldingsSortField field) {
    state = field == state.field ? state.toggled() : HoldingsSort.defaultFor(field);
  }
}

/// One snapshot per frame: rows and summary always come from the same prices.
/// Widgets read slices of it with select, so a tick only rebuilds what changed.
final holdingsViewProvider = Provider<HoldingsView>((ref) {
  final holdings = ref.watch(tradingAccountProvider.select((a) => a.holdings));
  final prices = ref.watch(livePricesProvider);
  final sort = ref.watch(holdingsSortProvider);

  final ltpBySymbol = <String, int>{
    for (final symbol in holdings.keys)
      if (prices[symbol] != null) symbol: prices[symbol]!.pricePaise,
  };
  final rows = PortfolioValuation.sort(
    PortfolioValuation.valuate(holdings.values, ltpBySymbol),
    sort,
  );

  return HoldingsView(rows: rows, summary: PortfolioValuation.summarize(rows));
});

class HoldingsView {
  HoldingsView({required List<HoldingValuation> rows, required this.summary})
      : _bySymbol = {for (final row in rows) row.symbol: row},
        order = SymbolOrder([for (final row in rows) row.symbol]);

  final Map<String, HoldingValuation> _bySymbol;
  final SymbolOrder order;
  final PortfolioSummary summary;

  HoldingValuation? rowFor(String symbol) => _bySymbol[symbol];
}

class SymbolOrder {
  const SymbolOrder(this.symbols);

  final List<String> symbols;

  bool get isEmpty => symbols.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is SymbolOrder && listEquals(other.symbols, symbols);

  @override
  int get hashCode => Object.hashAll(symbols);
}
