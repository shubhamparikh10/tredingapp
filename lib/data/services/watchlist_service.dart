import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../models/watchlist.dart';
import 'persistence_service.dart';

class WatchlistService extends GetxService {
  WatchlistService(this._persistence);

  final PersistenceService _persistence;
  final _uuid = const Uuid();

  final watchlists = <Watchlist>[].obs;
  final selectedIndex = 0.obs;

  Future<WatchlistService> init() async {
    final loaded = _persistence.loadWatchlists();
    if (loaded.isEmpty) {
      watchlists.add(Watchlist(
        id: _uuid.v4(),
        name: 'Watchlist 1',
        symbols: const ['RELIANCE', 'TCS', 'INFY'],
      ));
      await _persist();
    } else {
      watchlists.assignAll(loaded);
    }
    return this;
  }

  Watchlist? get selected {
    if (watchlists.isEmpty) return null;
    final i = selectedIndex.value.clamp(0, watchlists.length - 1);
    return watchlists[i];
  }

  void select(int index) {
    if (index >= 0 && index < watchlists.length) {
      selectedIndex.value = index;
    }
  }

  Future<void> create({String? name}) async {
    final n = watchlists.length + 1;
    watchlists.add(Watchlist(
      id: _uuid.v4(),
      name: name?.trim().isNotEmpty == true ? name!.trim() : 'Watchlist $n',
    ));
    selectedIndex.value = watchlists.length - 1;
    await _persist();
  }

  Future<void> rename(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final wl = watchlists.firstWhereOrNull((w) => w.id == id);
    if (wl == null) return;
    wl.name = trimmed;
    watchlists.refresh();
    await _persist();
  }

  Future<void> delete(String id) async {
    if (watchlists.length <= 1) return; // keep at least one
    final idx = watchlists.indexWhere((w) => w.id == id);
    if (idx < 0) return;
    watchlists.removeAt(idx);
    if (selectedIndex.value >= watchlists.length) {
      selectedIndex.value = watchlists.length - 1;
    }
    await _persist();
  }

  Future<void> addStock(String watchlistId, String symbol) async {
    final wl = watchlists.firstWhereOrNull((w) => w.id == watchlistId);
    if (wl == null) return;
    if (wl.symbols.contains(symbol)) return;
    wl.symbols.add(symbol);
    watchlists.refresh();
    await _persist();
  }

  Future<void> removeStock(String watchlistId, String symbol) async {
    final wl = watchlists.firstWhereOrNull((w) => w.id == watchlistId);
    if (wl == null) return;
    wl.symbols.remove(symbol);
    watchlists.refresh();
    await _persist();
  }

  Future<void> reorder(String watchlistId, int oldIndex, int newIndex) async {
    final wl = watchlists.firstWhereOrNull((w) => w.id == watchlistId);
    if (wl == null) return;
    var to = newIndex;
    if (to > oldIndex) to -= 1;
    final item = wl.symbols.removeAt(oldIndex);
    wl.symbols.insert(to, item);
    watchlists.refresh();
    await _persist();
  }

  Future<void> _persist() async {
    await _persistence.saveWatchlists(watchlists.toList());
  }
}
