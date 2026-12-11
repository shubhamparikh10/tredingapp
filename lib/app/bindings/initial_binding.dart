import 'package:get/get.dart';

import '../../data/services/market_feed_service.dart';
import '../../data/services/persistence_service.dart';
import '../../data/services/portfolio_service.dart';
import '../../data/services/watchlist_service.dart';
import '../../features/holdings/controllers/holdings_controller.dart';
import '../../features/live_prices/controllers/live_prices_controller.dart';
import '../../features/shell/shell_controller.dart';
import '../../features/watchlist/controllers/watchlist_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Services are registered in main() before runApp after async init.
    // fenix: recreate after Get.offAllNamed (e.g. order confirmation → shell).
    Get.lazyPut(() => ShellController(), fenix: true);
    Get.lazyPut(() => WatchlistController(), fenix: true);
    Get.lazyPut(() => LivePricesController(), fenix: true);
    Get.lazyPut(() => HoldingsController(), fenix: true);
  }
}

/// Register and init durable services before the first frame.
Future<void> bootstrapServices() async {
  final persistence =
      await Get.putAsync(() async => PersistenceService().init());
  final feed =
      await Get.putAsync(() async => MarketFeedService(persistence).init());
  await Get.putAsync(() async => PortfolioService(persistence, feed).init());
  await Get.putAsync(() async => WatchlistService(persistence).init());
}
