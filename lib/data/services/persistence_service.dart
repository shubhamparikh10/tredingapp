import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/holding.dart';
import '../models/order.dart';
import '../models/watchlist.dart';

/// Thin wrapper around SharedPreferences for durable app state.
class PersistenceService extends GetxService {
  static const _kWatchlists = 'watchlists_v1';
  static const _kHoldings = 'holdings_v1';
  static const _kOrders = 'orders_v1';
  static const _kBalance = 'wallet_balance_paise_v1';
  static const _kTickInterval = 'tick_interval_ms_v1';

  late SharedPreferences _prefs;

  Future<PersistenceService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // ── Watchlists ──────────────────────────────────────────────

  List<Watchlist> loadWatchlists() {
    final raw = _prefs.getString(_kWatchlists);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Watchlist.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    final encoded =
        jsonEncode(watchlists.map((w) => w.toJson()).toList());
    await _prefs.setString(_kWatchlists, encoded);
  }

  // ── Holdings ────────────────────────────────────────────────

  List<Holding> loadHoldings() {
    final raw = _prefs.getString(_kHoldings);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Holding.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveHoldings(List<Holding> holdings) async {
    final encoded =
        jsonEncode(holdings.map((h) => h.toJson()).toList());
    await _prefs.setString(_kHoldings, encoded);
  }

  // ── Orders ──────────────────────────────────────────────────

  List<Order> loadOrders() {
    final raw = _prefs.getString(_kOrders);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveOrders(List<Order> orders) async {
    final encoded = jsonEncode(orders.map((o) => o.toJson()).toList());
    await _prefs.setString(_kOrders, encoded);
  }

  // ── Wallet ──────────────────────────────────────────────────

  int? loadBalancePaise() => _prefs.getInt(_kBalance);

  Future<void> saveBalancePaise(int paise) async {
    await _prefs.setInt(_kBalance, paise);
  }

  // ── Feed config ─────────────────────────────────────────────

  int? loadTickIntervalMs() => _prefs.getInt(_kTickInterval);

  Future<void> saveTickIntervalMs(int ms) async {
    await _prefs.setInt(_kTickInterval, ms);
  }
}
