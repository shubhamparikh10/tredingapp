import 'dart:async';
import 'dart:math';

import 'package:get/get.dart';

import '../../core/constants/stocks.dart';
import '../models/price_tick.dart';
import 'persistence_service.dart';

/// Single source of truth for live prices across the entire app.
///
/// Each symbol has its own [Rx<PriceTick>] so UI widgets can subscribe
/// granularly and avoid rebuilding unrelated rows under high tick load.
class MarketFeedService extends GetxService {
  MarketFeedService(this._persistence);

  final PersistenceService _persistence;
  final _rng = Random();

  /// Per-symbol reactive ticks — widgets Obx on a single entry.
  final Map<String, Rx<PriceTick>> ticks = {};

  /// Current tick interval in ms (reactive for settings UI).
  final tickIntervalMs = FeedConfig.defaultTickIntervalMs.obs;

  Timer? _timer;
  bool _running = false;

  Future<MarketFeedService> init() async {
    final saved = _persistence.loadTickIntervalMs();
    if (saved != null && saved > 0) {
      tickIntervalMs.value = saved;
    }

    for (final symbol in StockUniverse.symbols) {
      final start = StockUniverse.startingPricesPaise[symbol]!;
      ticks[symbol] = PriceTick(
        symbol: symbol,
        ltpPaise: start,
        prevClosePaise: start,
        direction: 0,
        updatedAt: DateTime.now(),
      ).obs;
    }

    start();
    return this;
  }

  PriceTick of(String symbol) => ticks[symbol]!.value;

  Rx<PriceTick> rxOf(String symbol) => ticks[symbol]!;

  int ltpPaise(String symbol) => ticks[symbol]!.value.ltpPaise;

  void start() {
    if (_running) return;
    _running = true;
    _schedule();
  }

  void stop() {
    _running = false;
    _timer?.cancel();
    _timer = null;
  }

  Future<void> setTickIntervalMs(int ms) async {
    final clamped = ms.clamp(50, 5000);
    tickIntervalMs.value = clamped;
    await _persistence.saveTickIntervalMs(clamped);
    if (_running) {
      _timer?.cancel();
      _schedule();
    }
  }

  void _schedule() {
    _timer = Timer.periodic(
      Duration(milliseconds: tickIntervalMs.value),
      (_) => _emitCycle(),
    );
  }

  /// One cycle: emit an independent random walk tick for every stock.
  void _emitCycle() {
    final now = DateTime.now();
    for (final symbol in StockUniverse.symbols) {
      final current = ticks[symbol]!.value;
      final delta = _rng.nextInt(FeedConfig.maxMovePaise * 2 + 1) -
          FeedConfig.maxMovePaise;
      // Soft mean-reversion toward starting price so values stay realistic.
      final start = StockUniverse.startingPricesPaise[symbol]!;
      final drift = ((start - current.ltpPaise) * 0.02).round();
      var next = current.ltpPaise + delta + drift;
      if (next < 100) next = 100; // floor ₹1.00

      final direction = next.compareTo(current.ltpPaise);
      ticks[symbol]!.value = current.copyWith(
        ltpPaise: next,
        direction: direction,
        updatedAt: now,
      );
    }
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
