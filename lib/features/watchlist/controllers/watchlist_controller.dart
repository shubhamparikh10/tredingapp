import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/stocks.dart';
import '../../../data/services/watchlist_service.dart';

class WatchlistController extends GetxController {
  final _service = Get.find<WatchlistService>();

  WatchlistService get service => _service;

  void openTicket(String symbol) {
    Get.toNamed(AppRoutes.ticket, arguments: {'symbol': symbol});
  }

  Future<void> showCreateDialog() async {
    final name = await _promptName('New watchlist', '');
    if (name == null) return;
    await _service.create(name: name);
  }

  Future<void> showRenameDialog() async {
    final wl = _service.selected;
    if (wl == null) return;
    final name = await _promptName('Rename watchlist', wl.name);
    if (name == null) return;
    await _service.rename(wl.id, name);
  }

  Future<void> confirmDelete() async {
    final wl = _service.selected;
    if (wl == null) return;
    if (_service.watchlists.length <= 1) {
      Get.snackbar(
        'Cannot delete',
        'Keep at least one watchlist',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    final ok = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete watchlist?'),
        content: Text('Delete "${wl.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.down),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      HapticFeedback.mediumImpact();
      await _service.delete(wl.id);
    }
  }

  Future<void> showStockPicker() async {
    final wl = _service.selected;
    if (wl == null) return;
    final available = StockUniverse.symbols
        .where((s) => !wl.symbols.contains(s))
        .toList();
    if (available.isEmpty) {
      Get.snackbar(
        'All stocks added',
        'This watchlist already has all 10 stocks',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final picked = await Get.bottomSheet<String>(
      Container(
        constraints: BoxConstraints(
          maxHeight: Get.height * 0.62,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(
            top: BorderSide(color: AppColors.border),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Text(
                      'Add stock',
                      style: Get.textTheme.titleLarge?.copyWith(fontSize: 18),
                    ),
                    const Spacer(),
                    Text(
                      '${available.length} left',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: available.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                  ),
                  itemBuilder: (_, i) {
                    final s = available[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.accentSoft,
                        foregroundColor: AppColors.accent,
                        child: Text(
                          s.substring(0, 1),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      title: Text(
                        s,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        StockUniverse.nameOf(s),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      trailing: const Icon(
                        Icons.add_circle_outline,
                        color: AppColors.accent,
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Get.back(result: s);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
    if (picked != null) await _service.addStock(wl.id, picked);
  }

  Future<String?> _promptName(String title, String initial) async {
    final controller = TextEditingController(text: initial);
    return Get.dialog<String>(
      AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Name'),
          onSubmitted: (v) => Get.back(result: v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Get.back(result: controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
