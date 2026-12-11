/// Immutable snapshot of a stock's live price.
class PriceTick {
  const PriceTick({
    required this.symbol,
    required this.ltpPaise,
    required this.prevClosePaise,
    required this.direction,
    required this.updatedAt,
  });

  final String symbol;
  final int ltpPaise;
  final int prevClosePaise;

  /// -1 down, 0 flat, +1 up (relative to previous tick).
  final int direction;
  final DateTime updatedAt;

  int get changePaise => ltpPaise - prevClosePaise;

  double get changePercent {
    if (prevClosePaise == 0) return 0;
    return changePaise / prevClosePaise;
  }

  PriceTick copyWith({
    int? ltpPaise,
    int? prevClosePaise,
    int? direction,
    DateTime? updatedAt,
  }) {
    return PriceTick(
      symbol: symbol,
      ltpPaise: ltpPaise ?? this.ltpPaise,
      prevClosePaise: prevClosePaise ?? this.prevClosePaise,
      direction: direction ?? this.direction,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
