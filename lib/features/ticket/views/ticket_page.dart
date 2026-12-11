import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/animated_money.dart';
import '../../../app/widgets/app_scaffold_bg.dart';
import '../../../app/widgets/glass_panel.dart';
import '../../../core/constants/stocks.dart';
import '../../../core/utils/money.dart';
import '../../../data/models/order.dart';
import '../../../data/services/market_feed_service.dart';
import '../../../data/services/portfolio_service.dart';
import '../controllers/ticket_controller.dart';

class TicketPage extends GetView<TicketController> {
  const TicketPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final feed = Get.find<MarketFeedService>();
    final portfolio = Get.find<PortfolioService>();

    return AppScaffoldBg(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Order ticket'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () => Get.back(),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 480),
              curve: Curves.easeOutCubic,
              builder: (_, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, 16 * (1 - t)),
                  child: child,
                ),
              ),
              child: Obx(() {
                return GlassPanel(
                  child: Row(
                    children: [
                      const Icon(Icons.payments_outlined,
                          color: AppColors.accent, size: 20),
                      const SizedBox(width: 10),
                      Text('Available',
                          style: Theme.of(context).textTheme.bodySmall),
                      const Spacer(),
                      AnimatedMoney(
                        paise: portfolio.balancePaise.value,
                        size: 16,
                        weight: FontWeight.w700,
                      ),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            const SectionLabel('Stock'),
            const SizedBox(height: 8),
            Obx(() {
              return DropdownButtonFormField<String>(
                key: ValueKey(c.symbol.value),
                initialValue: c.symbol.value,
                dropdownColor: AppColors.surfaceRaised,
                items: StockUniverse.symbols
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text('$s · ${StockUniverse.nameOf(s)}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) c.setSymbol(v);
                },
              );
            }),
            const SizedBox(height: 16),
            Obx(() {
              final tick = feed.rxOf(c.symbol.value).value;
              final up = tick.changePaise >= 0;
              final color = up ? AppColors.up : AppColors.down;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 520),
                curve: Curves.easeOutBack,
                builder: (_, t, child) => Transform.scale(
                  scale: 0.96 + t * 0.04,
                  child: Opacity(opacity: t.clamp(0, 1), child: child),
                ),
                child: GlassPanel(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('Last traded price',
                              style: Theme.of(context).textTheme.bodySmall),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: up ? AppColors.upSoft : AppColors.downSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              Money.formatPercent(tick.changePercent),
                              style: moneyStyle(
                                size: 11,
                                weight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AnimatedMoney(
                            paise: tick.ltpPaise,
                            size: 32,
                            weight: FontWeight.w700,
                          ),
                          const SizedBox(width: 10),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: AnimatedMoney(
                              paise: tick.changePaise,
                              signed: true,
                              size: 13,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            Obx(() {
              final isBuy = c.side.value == OrderSide.buy;
              return Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SideTab(
                        label: 'Buy',
                        selected: isBuy,
                        color: AppColors.up,
                        onTap: () => c.setSide(OrderSide.buy),
                      ),
                    ),
                    Expanded(
                      child: _SideTab(
                        label: 'Sell',
                        selected: !isBuy,
                        color: AppColors.down,
                        onTap: () => c.setSide(OrderSide.sell),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
            Obx(() {
              final held = portfolio.heldQty(c.symbol.value);
              return Text(
                'Holding · $held shares',
                style: Theme.of(context).textTheme.bodySmall,
              );
            }),
            const SizedBox(height: 16),
            Obx(() {
              return TextField(
                controller: c.qtyController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: moneyStyle(size: 18, weight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  errorText: c.qtyError.value,
                  prefixIcon: const Icon(Icons.tag, size: 18),
                ),
                onChanged: c.onQtyChanged,
              );
            }),
            const SizedBox(height: 16),
            Obx(() {
              feed.rxOf(c.symbol.value).value;
              c.qtyText.value;
              return GlassPanel(
                child: Row(
                  children: [
                    Text('Order value',
                        style: Theme.of(context).textTheme.bodySmall),
                    const Spacer(),
                    AnimatedMoney(
                      paise: c.projectedValuePaise,
                      size: 18,
                      weight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ],
                ),
              );
            }),
            Obx(() {
              final err = c.submitError.value;
              if (err == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 200),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.down, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          err,
                          style: const TextStyle(
                            color: AppColors.down,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 28),
            Obx(() {
              final isBuy = c.side.value == OrderSide.buy;
              return SizedBox(
                width: double.infinity,
                height: 54,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  child: FilledButton(
                    onPressed: c.canSubmit
                        ? () {
                            HapticFeedback.mediumImpact();
                            c.submit();
                          }
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: isBuy ? AppColors.up : AppColors.down,
                      disabledBackgroundColor: AppColors.border,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      isBuy ? 'Place Buy Order' : 'Place Sell Order',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SideTab extends StatelessWidget {
  const _SideTab({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          color: selected ? color.withValues(alpha: 0.18) : Colors.transparent,
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.5) : Colors.transparent,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : AppColors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
