import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/glass_panel.dart';
import '../../../data/services/portfolio_service.dart';
import '../../../data/services/watchlist_service.dart';
import '../../../core/utils/money.dart';
import '../../live_prices/widgets/price_row.dart';
import '../controllers/watchlist_controller.dart';

class WatchlistPage extends GetView<WatchlistController> {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = Get.find<WatchlistService>();
    final portfolio = Get.find<PortfolioService>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 72),
        child: _PulseFab(onPressed: controller.showStockPicker),
      ),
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
                          'AUREA',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.accent,
                                letterSpacing: 2.4,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Watchlists',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: 28,
                              ),
                        ),
                      ],
                    ),
                  ),
                  _IconAction(
                    icon: Icons.edit_outlined,
                    tooltip: 'Rename',
                    onTap: controller.showRenameDialog,
                  ),
                  _IconAction(
                    icon: Icons.delete_outline,
                    tooltip: 'Delete',
                    onTap: controller.confirmDelete,
                  ),
                  _IconAction(
                    icon: Icons.create_new_folder_outlined,
                    tooltip: 'New',
                    onTap: controller.showCreateDialog,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Obx(() {
                return GlassPanel(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined,
                          size: 18, color: AppColors.accent),
                      const SizedBox(width: 10),
                      Text(
                        'Cash',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Spacer(),
                      Text(
                        Money.format(portfolio.balancePaise.value),
                        style: moneyStyle(
                          size: 15,
                          weight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 44,
              child: Obx(() {
                final lists = service.watchlists;
                final selected = service.selectedIndex.value;
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: lists.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final active = i == selected;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            service.select(i);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: active
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0x332ECC71),
                                        AppColors.accentSoft,
                                      ],
                                    )
                                  : null,
                              color: active ? null : AppColors.surfaceRaised,
                              border: Border.all(
                                color: active
                                    ? AppColors.accent.withValues(alpha: 0.55)
                                    : AppColors.borderSoft,
                              ),
                            ),
                            child: Text(
                              lists[i].name,
                              style: TextStyle(
                                color: active
                                    ? AppColors.accent
                                    : AppColors.textSecondary,
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const SectionLabel('Symbol'),
                  const Spacer(),
                  const SectionLabel('LTP'),
                  const SizedBox(width: 72),
                  const SectionLabel('Change'),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Obx(() {
                final wl = service.selected;
                if (wl == null) {
                  return EmptyStateView(
                    icon: Icons.bookmarks_outlined,
                    title: 'No watchlist',
                    subtitle: 'Create one to start tracking live prices.',
                    action: FilledButton(
                      onPressed: controller.showCreateDialog,
                      child: const Text('Create watchlist'),
                    ),
                  );
                }
                service.watchlists.length;
                final symbols = List<String>.from(wl.symbols);
                if (symbols.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.playlist_add,
                    title: 'Empty watchlist',
                    subtitle:
                        'Add from the 10 available stocks. Drag to reorder anytime.',
                    action: FilledButton.icon(
                      onPressed: controller.showStockPicker,
                      icon: const Icon(Icons.add),
                      label: const Text('Add stock'),
                    ),
                  );
                }
                return ReorderableListView.builder(
                  padding: const EdgeInsets.only(bottom: 120),
                  proxyDecorator: (child, index, animation) {
                    return AnimatedBuilder(
                      animation: animation,
                      builder: (_, __) {
                        final t = Curves.easeOut.transform(animation.value);
                        return Transform.scale(
                          scale: 1 + t * 0.03,
                          child: Material(
                            elevation: 8 * t,
                            color: AppColors.surfaceRaised,
                            borderRadius: BorderRadius.circular(12),
                            child: child,
                          ),
                        );
                      },
                    );
                  },
                  onReorder: (oldIndex, newIndex) {
                    HapticFeedback.lightImpact();
                    service.reorder(wl.id, oldIndex, newIndex);
                  },
                  itemCount: symbols.length,
                  itemBuilder: (_, index) {
                    final symbol = symbols[index];
                    return Dismissible(
                      key: ValueKey('${wl.id}_$symbol'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        padding: const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(
                          color: AppColors.downSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete_outline,
                            color: AppColors.down),
                      ),
                      onDismissed: (_) {
                        HapticFeedback.mediumImpact();
                        service.removeStock(wl.id, symbol);
                      },
                      child: PriceRow(
                        symbol: symbol,
                        staggerIndex: index,
                        onTap: () => controller.openTicket(symbol),
                        trailing: ReorderableDragStartListener(
                          index: index,
                          child: const Icon(
                            Icons.drag_indicator,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surfaceRaised,
        foregroundColor: AppColors.textSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.borderSoft),
        ),
      ),
      icon: Icon(icon, size: 18),
    );
  }
}

class _PulseFab extends StatefulWidget {
  const _PulseFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_PulseFab> createState() => _PulseFabState();
}

class _PulseFabState extends State<_PulseFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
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
      builder: (_, child) {
        final t = Curves.easeInOut.transform(_c.value);
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.18 + t * 0.18),
                blurRadius: 16 + t * 10,
                spreadRadius: t * 1.5,
              ),
            ],
          ),
          child: child,
        );
      },
      child: FloatingActionButton.extended(
        onPressed: widget.onPressed,
        elevation: 0,
        icon: const Icon(Icons.add),
        label: const Text('Add stock'),
      ),
    );
  }
}
