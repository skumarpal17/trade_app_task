/// Cost is kept as a total in paise so averaging never uses floating point.
class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.investedPaise,
  });

  final String symbol;
  final int quantity;
  final int investedPaise;

  int get averagePricePaise => _divideRounded(investedPaise, quantity);

  int currentValuePaise(int ltpPaise) => quantity * ltpPaise;

  int profitLossPaise(int ltpPaise) => currentValuePaise(ltpPaise) - investedPaise;

  Holding buy(int qty, int pricePaise) => Holding(
        symbol: symbol,
        quantity: quantity + qty,
        investedPaise: investedPaise + qty * pricePaise,
      );

  /// Returns null when the whole position is sold.
  Holding? sell(int qty) {
    final remaining = quantity - qty;
    if (remaining <= 0) return null;
    return Holding(
      symbol: symbol,
      quantity: remaining,
      investedPaise: _divideRounded(investedPaise * remaining, quantity),
    );
  }

  static int _divideRounded(int numerator, int denominator) =>
      (numerator * 2 + denominator) ~/ (denominator * 2);
}
