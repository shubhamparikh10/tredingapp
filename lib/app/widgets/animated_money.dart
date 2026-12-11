import 'package:flutter/material.dart';

import '../../core/utils/money.dart';
import '../theme/app_theme.dart';

/// Cross-fades / slides digits when a paise amount changes.
class AnimatedMoney extends StatelessWidget {
  const AnimatedMoney({
    super.key,
    required this.paise,
    this.size = 14,
    this.weight = FontWeight.w600,
    this.color = AppColors.textPrimary,
    this.signed = false,
    this.duration = const Duration(milliseconds: 220),
  });

  final int paise;
  final double size;
  final FontWeight weight;
  final Color color;
  final bool signed;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final text = signed ? Money.formatSigned(paise) : Money.format(paise);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) {
        final offset = Tween<Offset>(
          begin: const Offset(0, 0.35),
          end: Offset.zero,
        ).animate(anim);
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(position: offset, child: child),
        );
      },
      child: Text(
        text,
        key: ValueKey(paise),
        style: moneyStyle(size: size, weight: weight, color: color),
      ),
    );
  }
}

class AnimatedPercent extends StatelessWidget {
  const AnimatedPercent({
    super.key,
    required this.fraction,
    this.size = 12,
    this.color = AppColors.textPrimary,
  });

  final double fraction;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Money.formatPercent(fraction);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: child,
      ),
      child: Text(
        text,
        key: ValueKey(text),
        style: moneyStyle(size: size, weight: FontWeight.w500, color: color),
      ),
    );
  }
}
