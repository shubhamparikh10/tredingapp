import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/animated_money.dart';
import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/glass_panel.dart';
import '../../../app/widgets/stagger.dart';
import '../../../core/utils/money.dart';
import '../../../data/services/market_feed_service.dart';
import '../../../data/services/portfolio_service.dart';
import '../controllers/holdings_controller.dart';

class HoldingsPage extends GetView<HoldingsController> {
  const HoldingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = Get.find<MarketFeedService>();
    final portfolio = Get.find<PortfolioService>();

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
                        Text(
                          'PORTFOLIO',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.gold,
                                letterSpacing: 2.0,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Holdings',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontSize: 28),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<HoldingsSort>(
                    tooltip: 'Sort',
                    onSelected: controller.setSort,
                    color: AppColors.surfaceRaised,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: HoldingsSort.pnlDesc,
                        child: Text('P&L (high → low)'),
                      ),
                      PopupMenuItem(
                        value: HoldingsSort.symbolAsc,
                        child: Text('Symbol (A → Z)'),
                      ),
                      PopupMenuItem(
                        value: HoldingsSort.valueDesc,
                        child: Text('Current value'),
                      ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      child: const Icon(Icons.sort_rounded,
                          size: 20, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                portfolio.holdings.length;
                controller.sort.value;
                for (final h in portfolio.holdings) {
                  feed.rxOf(h.symbol).value;
                }

                if (portfolio.holdings.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.donut_large_outlined,
                    title: 'No holdings yet',
                    subtitle:
                        'Place a Buy order from Watchlist or Live Prices to open a position.',
                  );
                }

                final invested = controller.totalInvestedPaise();
                final current = controller.totalCurrentPaise();
                final pnl = controller.totalPnlPaise();
                final pnlPct = controller.totalPnlPercent();
                final rows = controller.sortedHoldings();

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                      child: _SummaryCard(
                        invested: invested,
                        current: current,
                        pnl: pnl,
                        pnlPct: pnlPct,
                        cash: portfolio.balancePaise.value,
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 110),
                        itemCount: rows.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final h = rows[i];
                          return StaggerIn(
                            index: i,
                            child: _HoldingCard(
                              key: ValueKey(h.symbol),
                              symbol: h.symbol,
                              quantity: h.quantity,
                              avgCostPaise: h.avgCostPaise,
                              onTap: () => controller.openTicket(h.symbol),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.invested,
    required this.current,
    required this.pnl,
    required this.pnlPct,
    required this.cash,
  });

  final int invested;
  final int current;
  final int pnl;
  final double pnlPct;
  final int cash;

  @override
  Widget build(BuildContext context) {
    final up = pnl >= 0;
    final color = up ? AppColors.up : AppColors.down;

    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Current value'),
          const SizedBox(height: 8),
          AnimatedMoney(
            paise: current,
            size: 28,
            weight: FontWeight.w700,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: up ? AppColors.upSoft : AppColors.downSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      up ? Icons.trending_up : Icons.trending_down,
                      size: 16,
                      color: color,
                    ),
                    const SizedBox(width: 4),
                    AnimatedMoney(
                      paise: pnl,
                      signed: true,
                      size: 13,
                      color: color,
                      weight: FontWeight.w700,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      Money.formatPercent(pnlPct),
                      style: moneyStyle(
                        size: 12,
                        weight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Invested',
                  value: Money.format(invested),
                ),
              ),
              Expanded(
                child: _MiniStat(
                  label: 'Cash',
                  value: Money.format(cash),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(value, style: moneyStyle(size: 13, weight: FontWeight.w600)),
      ],
    );
  }
}

class _HoldingCard extends StatelessWidget {
  const _HoldingCard({
    super.key,
    required this.symbol,
    required this.quantity,
    required this.avgCostPaise,
    required this.onTap,
  });

  final String symbol;
  final int quantity;
  final int avgCostPaise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final feed = Get.find<MarketFeedService>();

    return Obx(() {
      final tick = feed.rxOf(symbol).value;
      final ltp = tick.ltpPaise;
      final invested = quantity * avgCostPaise;
      final value = quantity * ltp;
      final pnl = value - invested;
      final pnlPct = invested == 0 ? 0.0 : pnl / invested;
      final up = pnl >= 0;
      final color = up ? AppColors.up : AppColors.down;

      return Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.surface.withValues(alpha: 0.75),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.22),
                          AppColors.surfaceRaised,
                        ],
                      ),
                    ),
                    child: Text(
                      symbol.substring(0, 1),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          symbol,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Qty $quantity · Avg ${Money.format(avgCostPaise)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      AnimatedMoney(
                        paise: value,
                        size: 14,
                        weight: FontWeight.w700,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${Money.formatSigned(pnl)} · ${Money.formatPercent(pnlPct)}',
                        style: moneyStyle(
                          size: 11,
                          weight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: (pnlPct.abs()).clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) {
                    return LinearProgressIndicator(
                      value: 0.15 + v * 0.85,
                      minHeight: 3,
                      backgroundColor: AppColors.borderSoft,
                      color: color.withValues(alpha: 0.7),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'LTP',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(width: 6),
                  AnimatedMoney(paise: ltp, size: 12, color: AppColors.textSecondary),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}
