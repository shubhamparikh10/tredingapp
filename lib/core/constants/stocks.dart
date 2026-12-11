/// The fixed universe of 10 stocks used throughout the app.
class StockUniverse {
  StockUniverse._();

  static const List<String> symbols = [
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
    'ICICIBANK',
    'SBIN',
    'ITC',
    'LT',
    'BHARTIARTL',
    'AXISBANK',
  ];

  /// Starting prices in paise (1 INR = 100 paise).
  static const Map<String, int> startingPricesPaise = {
    'RELIANCE': 285000, // ₹2,850.00
    'TCS': 385000, // ₹3,850.00
    'INFY': 152000, // ₹1,520.00
    'HDFCBANK': 168000, // ₹1,680.00
    'ICICIBANK': 112000, // ₹1,120.00
    'SBIN': 78000, // ₹780.00
    'ITC': 45000, // ₹450.00
    'LT': 345000, // ₹3,450.00
    'BHARTIARTL': 155000, // ₹1,550.00
    'AXISBANK': 110000, // ₹1,100.00
  };

  static String nameOf(String symbol) {
    const names = {
      'RELIANCE': 'Reliance Industries',
      'TCS': 'Tata Consultancy',
      'INFY': 'Infosys',
      'HDFCBANK': 'HDFC Bank',
      'ICICIBANK': 'ICICI Bank',
      'SBIN': 'State Bank of India',
      'ITC': 'ITC Limited',
      'LT': 'Larsen & Toubro',
      'BHARTIARTL': 'Bharti Airtel',
      'AXISBANK': 'Axis Bank',
    };
    return names[symbol] ?? symbol;
  }
}

/// Configurable tick rate for the mock market feed.
///
/// Default ~2 ticks/sec overall (~0.2/stock). Stress: 50+ ticks/sec overall.
class FeedConfig {
  FeedConfig._();

  /// Interval between feed cycles. Each cycle emits one tick for every stock.
  /// Default: 500ms → ~20 ticks/sec overall (2/sec per stock).
  static const int defaultTickIntervalMs = 500;

  /// Stress test: 200ms → 50 ticks/sec overall (5/sec per stock).
  static const int stressTickIntervalMs = 200;

  /// Max random move per tick in paise (±).
  static const int maxMovePaise = 80;
}
