enum HoldingsSortField { profitLoss, symbol, currentValue }

class HoldingsSort {
  const HoldingsSort(this.field, {required this.descending});

  static const initial = HoldingsSort(HoldingsSortField.profitLoss, descending: true);

  factory HoldingsSort.defaultFor(HoldingsSortField field) =>
      HoldingsSort(field, descending: field != HoldingsSortField.symbol);

  final HoldingsSortField field;
  final bool descending;

  HoldingsSort toggled() => HoldingsSort(field, descending: !descending);

  @override
  bool operator ==(Object other) =>
      other is HoldingsSort && other.field == field && other.descending == descending;

  @override
  int get hashCode => Object.hash(field, descending);
}
