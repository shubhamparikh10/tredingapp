import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trading_app/app/bindings/initial_binding.dart';
import 'package:trading_app/data/services/market_feed_service.dart';
import 'package:trading_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    await bootstrapServices();
  });

  tearDown(() {
    if (Get.isRegistered<MarketFeedService>()) {
      Get.find<MarketFeedService>().stop();
    }
    Get.reset();
  });

  testWidgets('app boots to watchlist shell', (tester) async {
    await tester.pumpWidget(const TradingApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Watchlists'), findsOneWidget);
    expect(find.text('AUREA'), findsOneWidget);

    // Dispose tree + clear any AnimationController frames before invariants check.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
