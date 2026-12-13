class PortfolioSummary {
  const PortfolioSummary({
    required this.investedPaise,
    required this.currentValuePaise,
  });

  static const empty = PortfolioSummary(investedPaise: 0, currentValuePaise: 0);

  final int investedPaise;
  final int currentValuePaise;

  int get profitLossPaise => currentValuePaise - investedPaise;

  double get profitLossPercent =>
      investedPaise == 0 ? 0 : profitLossPaise * 100 / investedPaise;

  @override
  bool operator ==(Object other) =>
      other is PortfolioSummary &&
      other.investedPaise == investedPaise &&
      other.currentValuePaise == currentValuePaise;

  @override
  int get hashCode => Object.hash(investedPaise, currentValuePaise);
}
