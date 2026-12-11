class Holding {
  Holding({
    required this.symbol,
    required this.quantity,
    required this.avgCostPaise,
  });

  final String symbol;
  int quantity;
  int avgCostPaise;

  int investedPaise() => quantity * avgCostPaise;

  int currentValuePaise(int ltpPaise) => quantity * ltpPaise;

  int pnlPaise(int ltpPaise) => currentValuePaise(ltpPaise) - investedPaise();

  double pnlPercent(int ltpPaise) {
    final invested = investedPaise();
    if (invested == 0) return 0;
    return pnlPaise(ltpPaise) / invested;
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'avgCostPaise': avgCostPaise,
      };

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      avgCostPaise: json['avgCostPaise'] as int,
    );
  }
}
