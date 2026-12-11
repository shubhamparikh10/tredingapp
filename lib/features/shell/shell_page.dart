import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/widgets/app_scaffold_bg.dart';
import '../holdings/views/holdings_page.dart';
import '../live_prices/views/live_prices_page.dart';
import '../watchlist/views/watchlist_page.dart';
import 'shell_controller.dart';
import 'widgets/floating_nav_bar.dart';

class ShellPage extends GetView<ShellController> {
  const ShellPage({super.key});

  static const _pages = [
    WatchlistPage(),
    LivePricesPage(),
    HoldingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffoldBg(
      child: Obx(() {
        final index = controller.tabIndex.value;
        return Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: IndexedStack(
            index: index,
            children: _pages,
          ),
          bottomNavigationBar: FloatingNavBar(
            index: index,
            onChanged: controller.changeTab,
          ),
        );
      }),
    );
  }
}
