class Watchlist {
  Watchlist({
    required this.id,
    required this.name,
    List<String>? symbols,
  }) : symbols = List<String>.from(symbols ?? const []);

  final String id;
  String name;
  final List<String> symbols;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'symbols': symbols,
      };

  factory Watchlist.fromJson(Map<String, dynamic> json) {
    return Watchlist(
      id: json['id'] as String,
      name: json['name'] as String,
      symbols: (json['symbols'] as List<dynamic>).cast<String>(),
    );
  }

  Watchlist copy() => Watchlist(id: id, name: name, symbols: symbols);
}
