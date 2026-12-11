import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_scaffold_bg.dart';
import '../../../app/widgets/glass_panel.dart';
import '../../../core/utils/money.dart';
import '../../../data/models/order.dart';

class OrderConfirmPage extends StatefulWidget {
  const OrderConfirmPage({super.key});

  @override
  State<OrderConfirmPage> createState() => _OrderConfirmPageState();
}

class _OrderConfirmPageState extends State<OrderConfirmPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = Get.arguments as Order;
    final isBuy = order.side == OrderSide.buy;
    final accent = isBuy ? AppColors.up : AppColors.accent;
    final time = DateFormat('dd MMM yyyy · HH:mm:ss').format(order.placedAt);
    final checkAnim = CurvedAnimation(parent: _c, curve: Curves.elasticOut);

    return AppScaffoldBg(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Order confirmed'),
          automaticallyImplyLeading: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),
              ScaleTransition(
                scale: checkAnim,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accent.withValues(alpha: 0.35),
                        accent.withValues(alpha: 0.05),
                      ],
                    ),
                    border: Border.all(color: accent.withValues(alpha: 0.5)),
                  ),
                  child: Icon(Icons.check_rounded, size: 48, color: accent),
                ),
              ),
              const SizedBox(height: 20),
              FadeTransition(
                opacity: _c,
                child: Text(
                  '${isBuy ? 'Bought' : 'Sold'} ${order.quantity} × ${order.symbol}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 22,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Executed at ${Money.format(order.ltpPaise)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.15),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: _c, curve: Curves.easeOutCubic),
                ),
                child: GlassPanel(
                  child: Column(
                    children: [
                      _row('Order value', Money.format(order.valuePaise)),
                      const Divider(height: 20),
                      _row('Side', isBuy ? 'BUY' : 'SELL'),
                      const Divider(height: 20),
                      _row('Time', time),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.shell),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: const Color(0xFF04201C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Back to portfolio',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Get.offNamed(
                  AppRoutes.ticket,
                  arguments: {'symbol': order.symbol},
                ),
                child: const Text('Place another order'),
              ),
              const SizedBox(height: 8),
              // subtle confetti-ish sparkles
              IgnorePointer(
                child: SizedBox(
                  height: 24,
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (_, __) {
                      return CustomPaint(
                        painter: _SparkPainter(_c.value, accent),
                        size: const Size(double.infinity, 24),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Row(
      children: [
        Text(k, style: const TextStyle(color: AppColors.textSecondary)),
        const Spacer(),
        Text(
          v,
          style: moneyStyle(size: 14, weight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: (1 - t) * 0.6);
    final rnd = math.Random(7);
    for (var i = 0; i < 12; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = size.height * (1 - t) * rnd.nextDouble();
      canvas.drawCircle(Offset(x, y), 1.5 + rnd.nextDouble() * 1.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkPainter oldDelegate) =>
      oldDelegate.t != t;
}
