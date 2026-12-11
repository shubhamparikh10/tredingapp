import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/animated_money.dart';
import '../../../app/widgets/stagger.dart';
import '../../../core/utils/money.dart';
import '../../../data/models/price_tick.dart';
import '../../../data/services/market_feed_service.dart';

/// Dense live price row — rebuilds only when [symbol]'s tick changes.
class PriceRow extends StatelessWidget {
  const PriceRow({
    super.key,
    required this.symbol,
    this.onTap,
    this.trailing,
    this.showFlash = true,
    this.subtitle,
    this.staggerIndex,
  });

  final String symbol;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showFlash;
  final String? subtitle;
  final int? staggerIndex;

  @override
  Widget build(BuildContext context) {
    final feed = Get.find<MarketFeedService>();
    Widget row = Obx(() {
      final tick = feed.rxOf(symbol).value;
      return _FlashTile(
        key: ValueKey(symbol),
        tick: tick,
        showFlash: showFlash,
        onTap: onTap,
        trailing: trailing,
        subtitle: subtitle,
      );
    });
    if (staggerIndex != null) {
      row = StaggerIn(index: staggerIndex!, child: row);
    }
    return row;
  }
}

class _FlashTile extends StatefulWidget {
  const _FlashTile({
    super.key,
    required this.tick,
    required this.showFlash,
    this.onTap,
    this.trailing,
    this.subtitle,
  });

  final PriceTick tick;
  final bool showFlash;
  final VoidCallback? onTap;
  final Widget? trailing;
  final String? subtitle;

  @override
  State<_FlashTile> createState() => _FlashTileState();
}

class _FlashTileState extends State<_FlashTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash;
  late final Animation<double> _pulse;
  int _lastLtp = 0;
  int _lastDir = 0;

  @override
  void initState() {
    super.initState();
    _flash = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _pulse = CurvedAnimation(parent: _flash, curve: Curves.easeOutCubic);
    _lastLtp = widget.tick.ltpPaise;
  }

  @override
  void didUpdateWidget(covariant _FlashTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showFlash &&
        widget.tick.ltpPaise != _lastLtp &&
        widget.tick.direction != 0) {
      _lastDir = widget.tick.direction;
      _lastLtp = widget.tick.ltpPaise;
      _flash.forward(from: 0).then((_) {
        if (mounted) _flash.reverse();
      });
    } else {
      _lastLtp = widget.tick.ltpPaise;
    }
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tick = widget.tick;
    final up = tick.changePaise >= 0;
    final changeColor = up ? AppColors.up : AppColors.down;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final flashColor = _lastDir > 0
            ? AppColors.flashUp
            : (_lastDir < 0 ? AppColors.flashDown : Colors.transparent);
        final edge = _lastDir > 0
            ? AppColors.up
            : (_lastDir < 0 ? AppColors.down : Colors.transparent);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Color.lerp(Colors.transparent, flashColor, _pulse.value),
            border: Border(
              left: BorderSide(
                color: Color.lerp(Colors.transparent, edge, _pulse.value)!,
                width: 3,
              ),
            ),
          ),
          child: child,
        );
      },
      child: Pressable(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tick.symbol,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 14,
                            letterSpacing: 0.4,
                          ),
                    ),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        widget.subtitle!,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ScaleTransition(
                    scale: Tween(begin: 1.0, end: 1.04).animate(_pulse),
                    child: AnimatedMoney(
                      paise: tick.ltpPaise,
                      size: 14,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AnimatedMoney(
                      paise: tick.changePaise,
                      signed: true,
                      size: 12,
                      color: changeColor,
                      weight: FontWeight.w600,
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: up ? AppColors.upSoft : AppColors.downSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        Money.formatPercent(tick.changePercent),
                        style: moneyStyle(
                          size: 11,
                          weight: FontWeight.w600,
                          color: changeColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.trailing != null) ...[
                const SizedBox(width: 8),
                widget.trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
