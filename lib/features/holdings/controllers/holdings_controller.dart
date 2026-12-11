import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../data/models/holding.dart';
import '../../../data/services/market_feed_service.dart';
import '../../../data/services/portfolio_service.dart';

enum HoldingsSort { pnlDesc, symbolAsc, valueDesc }

class HoldingsController extends GetxController {
  final portfolio = Get.find<PortfolioService>();
  final feed = Get.find<MarketFeedService>();

  final sort = HoldingsSort.pnlDesc.obs;

  void setSort(HoldingsSort s) => sort.value = s;

  List<Holding> sortedHoldings() {
    final list = List<Holding>.from(portfolio.holdings);
    switch (sort.value) {
      case HoldingsSort.pnlDesc:
        list.sort((a, b) {
          final pa = a.pnlPaise(feed.ltpPaise(a.symbol));
          final pb = b.pnlPaise(feed.ltpPaise(b.symbol));
          return pb.compareTo(pa);
        });
      case HoldingsSort.symbolAsc:
        list.sort((a, b) => a.symbol.compareTo(b.symbol));
      case HoldingsSort.valueDesc:
        list.sort((a, b) {
          final va = a.currentValuePaise(feed.ltpPaise(a.symbol));
          final vb = b.currentValuePaise(feed.ltpPaise(b.symbol));
          return vb.compareTo(va);
        });
    }
    return list;
  }

  int totalInvestedPaise() =>
      portfolio.holdings.fold(0, (s, h) => s + h.investedPaise());

  int totalCurrentPaise() => portfolio.holdings.fold(
        0,
        (s, h) => s + h.currentValuePaise(feed.ltpPaise(h.symbol)),
      );

  int totalPnlPaise() => totalCurrentPaise() - totalInvestedPaise();

  double totalPnlPercent() {
    final inv = totalInvestedPaise();
    if (inv == 0) return 0;
    return totalPnlPaise() / inv;
  }

  void openTicket(String symbol) {
    Get.toNamed(AppRoutes.ticket, arguments: {'symbol': symbol});
  }
}
