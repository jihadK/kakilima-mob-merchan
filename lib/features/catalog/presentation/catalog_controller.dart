import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/load_state.dart';
import '../../home/presentation/home_controller.dart';
import '../data/catalog_repository.dart';
import '../domain/catalog_item.dart';

/// Keadaan H22: katalog + sakelar yang masih "Menunggu sinyal".
class CatalogState {
  const CatalogState({this.load = const LoadState(), this.pending = const {}});

  final LoadState<Catalog> load;

  /// Id dagangan yang sakelarnya belum terkirim (antri NFR-04).
  final Set<int> pending;

  Catalog? get catalog => load.data;

  CatalogState copyWith({LoadState<Catalog>? load, Set<int>? pending}) =>
      CatalogState(load: load ?? this.load, pending: pending ?? this.pending);
}

/// Hasil geser sakelar Tersedia/Habis.
enum ToggleOutcome {
  /// Terkirim.
  sent,

  /// Sinyal putus — tampil seketika, dikirim otomatis (tag "Menunggu sinyal").
  queued,

  /// Stok dihitung & 0 → lembar "Isi jumlah stok dulu" (AT2-06).
  needsStock,

  /// Ditolak server — sakelar dikembalikan.
  rejected,
}

class CatalogController extends Notifier<CatalogState> {
  late final RetryQueue<int, bool> _queue;

  CatalogRepository get _repo => ref.read(catalogRepositoryProvider);

  @override
  CatalogState build() {
    _queue = RetryQueue<int, bool>(
      send: (id, available) async {
        final saved = await _repo.setAvailability(id, available: available);
        _replace(saved);
      },
      onSent: (id) => _setPending(id, false),
      onRejected: (id, _) {
        _setPending(id, false);
        load();
      },
    );
    ref.onDispose(_queue.dispose);
    Future.microtask(load);
    return const CatalogState(load: LoadState(loading: true));
  }

  Future<void> load() async {
    state = state.copyWith(
      load: state.load.copyWith(loading: true, error: state.load.error),
    );
    try {
      final c = await _repo.list();
      if (!ref.mounted) return;
      state = state.copyWith(load: LoadState(data: _withPending(c)));
    } on KlApiException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        load: state.load.copyWith(loading: false, error: e),
      );
    }
  }

  /// Nilai sakelar yang masih antri tetap menang atas data server lama.
  Catalog _withPending(Catalog c) {
    final queued = _queue.keys;
    if (queued.isEmpty) return c;
    final local = {for (final p in state.catalog?.items ?? []) p.id: p};
    return Catalog(
      max: c.max,
      items: [
        for (final p in c.items)
          queued.contains(p.id) && local[p.id] != null
              ? p.copyWith(isAvailable: local[p.id]!.isAvailable)
              : p,
      ],
    );
  }

  CatalogItem? byId(int id) {
    for (final p in state.catalog?.items ?? const <CatalogItem>[]) {
      if (p.id == id) return p;
    }
    return null;
  }

  void _setItems(List<CatalogItem> items) {
    final next = Catalog(items: items, max: state.catalog?.max ?? 200);
    state = state.copyWith(load: LoadState(data: next));
    // Ringkasan baris Dagangan di Beranda ikut berubah tanpa memuat ulang.
    ref.read(homeControllerProvider.notifier).catalogChanged(next);
  }

  void _replace(CatalogItem item) {
    if (!ref.mounted) return;
    final items = [...?state.catalog?.items];
    final i = items.indexWhere((p) => p.id == item.id);
    if (i < 0) {
      items.insert(0, item);
    } else {
      items[i] = item;
    }
    _setItems(items);
  }

  void _setPending(int id, bool on) {
    if (!ref.mounted) return;
    final next = {...state.pending};
    on ? next.add(id) : next.remove(id);
    state = state.copyWith(pending: next);
  }

  /// Geser sakelar (E43) — tampil seketika, lalu dikirim.
  Future<ToggleOutcome> toggle(CatalogItem item, bool available) async {
    if (available && item.trackStock && (item.stockQty ?? 0) <= 0) {
      return ToggleOutcome.needsStock;
    }
    final before = item;
    _replace(item.copyWith(isAvailable: available));
    if (_queue.contains(item.id)) {
      _queue.enqueue(item.id, available);
      return ToggleOutcome.queued;
    }
    try {
      final saved = await _repo.setAvailability(item.id, available: available);
      _replace(saved);
      return ToggleOutcome.sent;
    } on KlApiException catch (e) {
      if (e.isOffline) {
        _queue.enqueue(item.id, available);
        _setPending(item.id, true);
        return ToggleOutcome.queued;
      }
      _replace(before);
      return ToggleOutcome.rejected;
    }
  }

  /// Lembar stok: simpan jumlah lalu Tersedia (E42; 0→>0 = Tersedia, AT2-06).
  Future<CatalogItem> saveStockAndAvailable(CatalogItem item, int qty) async {
    final saved = await _repo.update(
      item.id,
      CatalogDraft(
        name: item.name,
        price: item.price,
        unit: item.unit,
        description: item.description,
        trackStock: true,
        stockQty: qty,
      ),
      updatedAt: item.updatedAt,
    );
    final available = saved.isAvailable
        ? saved
        : await _repo.setAvailability(item.id, available: true);
    _replace(available);
    return available;
  }

  /// E45 urutan baru (semua id).
  Future<void> reorder(List<int> ids) async {
    final c = await _repo.reorder(ids);
    if (!ref.mounted) return;
    _setItems(c.items);
  }

  /// Sesudah H23 Simpan.
  void upsert(CatalogItem item) => _replace(item);

  void removeLocal(int id) {
    final items = [...?state.catalog?.items]..removeWhere((p) => p.id == id);
    _setItems(items);
  }
}

final catalogControllerProvider =
    NotifierProvider<CatalogController, CatalogState>(CatalogController.new);
