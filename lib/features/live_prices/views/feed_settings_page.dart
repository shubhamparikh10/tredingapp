import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_scaffold_bg.dart';
import '../../../app/widgets/glass_panel.dart';
import '../../../core/constants/stocks.dart';
import '../../../data/services/market_feed_service.dart';

class FeedSettingsPage extends StatelessWidget {
  const FeedSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = Get.find<MarketFeedService>();

    return AppScaffoldBg(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Feed settings'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () => Get.back(),
          ),
        ),
        body: Obx(() {
          final ms = feed.tickIntervalMs.value.toDouble();
          final tpsOverall = (1000 / ms) * StockUniverse.symbols.length;
          final tpsPer = 1000 / ms;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Tick interval',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Lower interval = more ticks. Stress ≈ ${FeedConfig.stressTickIntervalMs}ms '
                '(≥5 ticks/sec per stock).',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        '${ms.round()} ms',
                        key: ValueKey(ms.round()),
                        style: moneyStyle(
                          size: 36,
                          weight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.accent,
                        inactiveTrackColor: AppColors.border,
                        thumbColor: AppColors.accent,
                        overlayColor: AppColors.accentSoft,
                      ),
                      child: Slider(
                        value: ms.clamp(50, 2000),
                        min: 50,
                        max: 2000,
                        divisions: 39,
                        label: '${ms.round()} ms',
                        onChanged: (v) => feed.setTickIntervalMs(v.round()),
                      ),
                    ),
                    _stat('Per stock', '${tpsPer.toStringAsFixed(1)} ticks/sec'),
                    _stat(
                      'Overall',
                      '${tpsOverall.toStringAsFixed(0)} ticks/sec',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _preset('Calm · 1s', 1000, feed),
                  _preset(
                    'Default · 500ms',
                    FeedConfig.defaultTickIntervalMs,
                    feed,
                  ),
                  _preset(
                    'Stress · 200ms',
                    FeedConfig.stressTickIntervalMs,
                    feed,
                  ),
                  _preset('Max · 50ms', 50, feed),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _stat(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(k, style: const TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Text(v, style: moneyStyle(size: 13, weight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _preset(String label, int ms, MarketFeedService feed) {
    return ActionChip(
      label: Text(label),
      onPressed: () => feed.setTickIntervalMs(ms),
      backgroundColor: AppColors.surfaceRaised,
      side: const BorderSide(color: AppColors.border),
      labelStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
    );
  }
}
