import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/glass_panel.dart';
import '../../../core/constants/stocks.dart';
import '../../../data/services/market_feed_service.dart';
import '../controllers/live_prices_controller.dart';
import '../widgets/price_row.dart';

class LivePricesPage extends GetView<LivePricesController> {
  const LivePricesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = Get.find<MarketFeedService>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const _LiveDot(),
                            const SizedBox(width: 8),
                            Text(
                              'MARKET FEED',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: AppColors.up,
                                    letterSpacing: 2.0,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Live Prices',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontSize: 28),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Feed settings',
                    onPressed: controller.openFeedSettings,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceRaised,
                      foregroundColor: AppColors.accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.borderSoft),
                      ),
                    ),
                    icon: const Icon(Icons.tune_rounded, size: 20),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Obx(() {
                final ms = feed.tickIntervalMs.value;
                final tps = (1000 / ms * StockUniverse.symbols.length);
                return GlassPanel(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          label: 'Interval',
                          value: '${ms}ms',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 28,
                        color: AppColors.borderSoft,
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Throughput',
                          value: '${tps.toStringAsFixed(0)}/s',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 28,
                        color: AppColors.borderSoft,
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Universe',
                          value: '${StockUniverse.symbols.length}',
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text('SYMBOL',
                        style: Theme.of(context).textTheme.labelSmall),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'LTP',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'CHG / %',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 110),
                itemCount: controller.symbols.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                ),
                itemBuilder: (_, i) {
                  final symbol = controller.symbols[i];
                  return PriceRow(
                    symbol: symbol,
                    staggerIndex: i,
                    subtitle: StockUniverse.nameOf(symbol),
                    onTap: () => controller.openTicket(symbol),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: moneyStyle(size: 14, weight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot();

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = _c.value;
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.up,
            boxShadow: [
              BoxShadow(
                color: AppColors.up.withValues(alpha: 0.25 + t * 0.45),
                blurRadius: 4 + t * 8,
                spreadRadius: t * 1.5,
              ),
            ],
          ),
          child: Transform.scale(
            scale: 0.85 + math.sin(t * math.pi) * 0.15,
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}
