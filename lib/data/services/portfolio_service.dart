import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/money.dart';
import '../models/holding.dart';
import '../models/order.dart';
import 'market_feed_service.dart';
import 'persistence_service.dart';

class OrderResult {
  const OrderResult.ok(this.order) : error = null;
  const OrderResult.fail(this.error) : order = null;

  final Order? order;
  final String? error;
  bool get isOk => order != null;
}

/// In-memory wallet, holdings, and order history with persistence.
class PortfolioService extends GetxService {
  PortfolioService(this._persistence, this._feed);

  final PersistenceService _persistence;
  final MarketFeedService _feed;
  final _uuid = const Uuid();

  /// Starting wallet: ₹1,00,000.00
  static const int defaultBalancePaise = 10000000;

  final balancePaise = 0.obs;
  final holdings = <Holding>[].obs;
  final orders = <Order>[].obs;

  Future<PortfolioService> init() async {
    balancePaise.value =
        _persistence.loadBalancePaise() ?? defaultBalancePaise;
    holdings.assignAll(_persistence.loadHoldings());
    orders.assignAll(_persistence.loadOrders());
    return this;
  }

  Holding? holdingOf(String symbol) {
    try {
      return holdings.firstWhere((h) => h.symbol == symbol);
    } catch (_) {
      return null;
    }
  }

  int heldQty(String symbol) => holdingOf(symbol)?.quantity ?? 0;

  OrderResult placeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) {
    if (quantity <= 0) {
      return const OrderResult.fail('Quantity must be a positive whole number');
    }

    final ltp = _feed.ltpPaise(symbol);
    final value = Money.orderValue(quantity, ltp);

    if (side == OrderSide.buy) {
      if (value > balancePaise.value) {
        return OrderResult.fail(
          'Insufficient balance. Need ${Money.format(value)}, '
          'have ${Money.format(balancePaise.value)}',
        );
      }
      balancePaise.value -= value;
      _applyBuy(symbol, quantity, ltp);
    } else {
      final held = heldQty(symbol);
      if (quantity > held) {
        return OrderResult.fail(
          'Not enough quantity. Holding $held, tried to sell $quantity',
        );
      }
      balancePaise.value += value;
      _applySell(symbol, quantity);
    }

    final order = Order(
      id: _uuid.v4(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      ltpPaise: ltp,
      valuePaise: value,
      placedAt: DateTime.now(),
    );
    orders.insert(0, order);
    _persist();
    return OrderResult.ok(order);
  }

  void _applyBuy(String symbol, int qty, int pricePaise) {
    final existing = holdingOf(symbol);
    if (existing == null) {
      holdings.add(Holding(
        symbol: symbol,
        quantity: qty,
        avgCostPaise: pricePaise,
      ));
    } else {
      existing.avgCostPaise = Money.weightedAvgPaise(
        oldQty: existing.quantity,
        oldAvgPaise: existing.avgCostPaise,
        buyQty: qty,
        buyPricePaise: pricePaise,
      );
      existing.quantity += qty;
      holdings.refresh();
    }
  }

  void _applySell(String symbol, int qty) {
    final existing = holdingOf(symbol);
    if (existing == null) return;
    existing.quantity -= qty;
    if (existing.quantity <= 0) {
      holdings.remove(existing);
    } else {
      holdings.refresh();
    }
  }

  Future<void> _persist() async {
    await _persistence.saveBalancePaise(balancePaise.value);
    await _persistence.saveHoldings(holdings.toList());
    await _persistence.saveOrders(orders.toList());
  }
}
