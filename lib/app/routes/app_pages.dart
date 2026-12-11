import 'package:get/get.dart';

import '../../features/live_prices/views/feed_settings_page.dart';
import '../../features/shell/shell_page.dart';
import '../../features/ticket/bindings/ticket_binding.dart';
import '../../features/ticket/views/order_confirm_page.dart';
import '../../features/ticket/views/ticket_page.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = <GetPage>[
    GetPage(name: AppRoutes.shell, page: () => const ShellPage()),
    GetPage(
      name: AppRoutes.ticket,
      page: () => const TicketPage(),
      binding: TicketBinding(),
    ),
    GetPage(
      name: AppRoutes.orderConfirm,
      page: () => const OrderConfirmPage(),
    ),
    GetPage(
      name: AppRoutes.feedSettings,
      page: () => const FeedSettingsPage(),
    ),
  ];
}
