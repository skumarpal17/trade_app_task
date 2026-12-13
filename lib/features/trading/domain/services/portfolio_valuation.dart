import 'package:trade_app_task/features/trading/domain/entities/holding.dart';
import 'package:trade_app_task/features/trading/domain/entities/holding_valuation.dart';
import 'package:trade_app_task/features/trading/domain/entities/holdings_sort.dart';
import 'package:trade_app_task/features/trading/domain/entities/portfolio_summary.dart';

class PortfolioValuation {
  PortfolioValuation._();

  /// Falls back to the average price when a symbol has no LTP yet.
  static List<HoldingValuation> valuate(
    Iterable<Holding> holdings,
    Map<String, int> ltpBySymbol,
  ) {
    return [
      for (final holding in holdings)
        HoldingValuation(
          symbol: holding.symbol,
          quantity: holding.quantity,
          averagePricePaise: holding.averagePricePaise,
          investedPaise: holding.investedPaise,
          ltpPaise: ltpBySymbol[holding.symbol] ?? holding.averagePricePaise,
        ),
    ];
  }

  static PortfolioSummary summarize(Iterable<HoldingValuation> rows) {
    var invested = 0;
    var current = 0;
    for (final row in rows) {
      invested += row.investedPaise;
      current += row.currentValuePaise;
    }
    return PortfolioSummary(investedPaise: invested, currentValuePaise: current);
  }

  /// Ties are broken by symbol so the order is stable between ticks.
  static List<HoldingValuation> sort(
    Iterable<HoldingValuation> rows,
    HoldingsSort sort,
  ) {
    int compareField(HoldingValuation a, HoldingValuation b) {
      switch (sort.field) {
        case HoldingsSortField.profitLoss:
          return a.profitLossPaise.compareTo(b.profitLossPaise);
        case HoldingsSortField.symbol:
          return a.symbol.compareTo(b.symbol);
        case HoldingsSortField.currentValue:
          return a.currentValuePaise.compareTo(b.currentValuePaise);
      }
    }

    return [...rows]
      ..sort((a, b) {
        final result = compareField(a, b);
        if (result != 0) return sort.descending ? -result : result;
        return a.symbol.compareTo(b.symbol);
      });
  }
}
