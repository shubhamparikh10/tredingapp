enum OrderSide { buy, sell }

class Order {
  Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.ltpPaise,
    required this.valuePaise,
    required this.placedAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int ltpPaise;
  final int valuePaise;
  final DateTime placedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'side': side.name,
        'quantity': quantity,
        'ltpPaise': ltpPaise,
        'valuePaise': valuePaise,
        'placedAt': placedAt.toIso8601String(),
      };

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: OrderSide.values.byName(json['side'] as String),
      quantity: json['quantity'] as int,
      ltpPaise: json['ltpPaise'] as int,
      valuePaise: json['valuePaise'] as int,
      placedAt: DateTime.parse(json['placedAt'] as String),
    );
  }
}
