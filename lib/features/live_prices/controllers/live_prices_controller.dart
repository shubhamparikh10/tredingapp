import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/stocks.dart';
import '../../../data/services/market_feed_service.dart';

class LivePricesController extends GetxController {
  final feed = Get.find<MarketFeedService>();

  List<String> get symbols => StockUniverse.symbols;

  void openTicket(String symbol) {
    Get.toNamed(AppRoutes.ticket, arguments: {'symbol': symbol});
  }

  void openFeedSettings() {
    Get.toNamed(AppRoutes.feedSettings);
  }
}
