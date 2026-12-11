import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/stocks.dart';
import '../../../core/utils/money.dart';
import '../../../data/models/order.dart';
import '../../../data/services/market_feed_service.dart';
import '../../../data/services/portfolio_service.dart';

class TicketController extends GetxController {
  final feed = Get.find<MarketFeedService>();
  final portfolio = Get.find<PortfolioService>();

  final symbol = ''.obs;
  final side = OrderSide.buy.obs;
  final qtyText = ''.obs;
  final qtyError = RxnString();
  final submitError = RxnString();

  late final TextEditingController qtyController;

  @override
  void onInit() {
    super.onInit();
    qtyController = TextEditingController();
    final args = Get.arguments;
    if (args is Map && args['symbol'] is String) {
      symbol.value = args['symbol'] as String;
    } else {
      symbol.value = StockUniverse.symbols.first;
    }
    if (args is Map && args['side'] is OrderSide) {
      side.value = args['side'] as OrderSide;
    }
  }

  @override
  void onClose() {
    qtyController.dispose();
    super.onClose();
  }

  int? get quantity {
    final raw = qtyText.value.trim();
    if (raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  int get projectedValuePaise {
    final q = quantity;
    if (q == null || q <= 0) return 0;
    return Money.orderValue(q, feed.ltpPaise(symbol.value));
  }

  void setSide(OrderSide s) {
    side.value = s;
    submitError.value = null;
    _validateQty();
  }

  void setSymbol(String s) {
    symbol.value = s;
    submitError.value = null;
  }

  void onQtyChanged(String value) {
    qtyText.value = value;
    submitError.value = null;
    _validateQty();
  }

  void _validateQty() {
    final raw = qtyText.value.trim();
    if (raw.isEmpty) {
      qtyError.value = null;
      return;
    }
    if (raw.contains('.') || raw.contains(',') || raw.contains('-')) {
      qtyError.value = 'Enter a whole number greater than zero';
      return;
    }
    final q = int.tryParse(raw);
    if (q == null) {
      qtyError.value = 'Invalid quantity';
      return;
    }
    if (q <= 0) {
      qtyError.value = 'Quantity must be greater than zero';
      return;
    }
    if (side.value == OrderSide.sell) {
      final held = portfolio.heldQty(symbol.value);
      if (q > held) {
        qtyError.value = 'You hold only $held shares';
        return;
      }
    }
    qtyError.value = null;
  }

  bool get canSubmit {
    final q = quantity;
    return q != null &&
        q > 0 &&
        qtyError.value == null &&
        symbol.value.isNotEmpty;
  }

  void submit() {
    _validateQty();
    if (!canSubmit) {
      if (qtyText.value.trim().isEmpty) {
        qtyError.value = 'Enter quantity';
      }
      return;
    }

    final result = portfolio.placeOrder(
      symbol: symbol.value,
      side: side.value,
      quantity: quantity!,
    );

    if (!result.isOk) {
      submitError.value = result.error;
      return;
    }

    Get.offNamed(
      AppRoutes.orderConfirm,
      arguments: result.order,
    );
  }
}
