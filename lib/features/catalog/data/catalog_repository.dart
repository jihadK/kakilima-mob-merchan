import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart' show MultipartFile;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/data_source.dart';
import '../../../common/fake/fake_lapak_store.dart';
import '../domain/catalog_item.dart';

/// Dagangan milik sendiri (E40–E45). Semua melempar [KlApiException].
abstract interface class CatalogRepository {
  Future<Catalog> list();
  Future<CatalogItem> create(CatalogDraft draft);
  Future<CatalogItem> update(int id, CatalogDraft draft, {DateTime? updatedAt});
  Future<void> delete(int id);
  Future<CatalogItem> setAvailability(int id, {required bool available});
  Future<Catalog> reorder(List<int> ids);
}

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => ref.watch(useFakeSellerDataProvider)
      ? FakeCatalogRepository(ref.watch(fakeLapakStoreProvider))
      : ApiCatalogRepository(ref.watch(klApiProvider)),
);

/// Implementasi asli lewat klien hasil generate (`LapakApi`).
class ApiCatalogRepository implements CatalogRepository {
  ApiCatalogRepository(this._api);

  final KakilimaApi _api;

  LapakApi get _lapak => _api.getLapakApi();

  static CatalogItem map(OwnProduct p) => CatalogItem(
    id: p.id,
    name: p.name,
    price: p.price,
    unit: p.unit,
    description: p.description,
    photos: [
      for (final f in p.photos)
        CatalogPhoto(id: f.id, url: f.url, thumbUrl: f.thumbUrl),
    ],
    isAvailable: p.isAvailable,
    trackStock: p.trackStock,
    stockQty: p.stockQty,
    sortOrder: p.sortOrder,
    hiddenByAdmin: p.hiddenByAdmin == null
        ? null
        : HiddenByAdmin(
            reason: p.hiddenByAdmin!.reason,
            note: p.hiddenByAdmin!.note,
          ),
    updatedByAdmin: p.updatedByAdmin,
    updatedAt: p.updatedAt,
  );

  static Catalog mapList(OwnProductListResponse r) =>
      Catalog(items: r.data.map(map).toList(), max: r.meta.max);

  Future<BuiltList<MultipartFile>?> _photos(List<String> paths) async =>
      paths.isEmpty
      ? null
      : BuiltList<MultipartFile>([for (final p in paths) await photoPart(p)]);

  @override
  Future<Catalog> list() => guardApi(() async {
    final r = await _lapak.listOwnProducts();
    return mapList(r.data!);
  });

  @override
  Future<CatalogItem> create(CatalogDraft d) => guardApi(() async {
    final r = await _lapak.createOwnProduct(
      name: d.name,
      price: d.price,
      unit: d.unit,
      description: d.description,
      photosLeftSquareBracketRightSquareBracket: await _photos(d.newPhotoPaths),
      trackStock: d.trackStock,
      stockQty: d.trackStock ? d.stockQty : null,
    );
    return map(r.data!.data);
  });

  @override
  Future<CatalogItem> update(int id, CatalogDraft d, {DateTime? updatedAt}) =>
      guardApi(() async {
        final r = await _lapak.updateOwnProduct(
          productId: id,
          updatedAt: updatedAt,
          name: d.name,
          price: d.price,
          unit: d.unit ?? '',
          description: d.description ?? '',
          photosLeftSquareBracketRightSquareBracket: await _photos(
            d.newPhotoPaths,
          ),
          removePhotoIdsLeftSquareBracketRightSquareBracket:
              d.removePhotoIds.isEmpty ? null : BuiltList(d.removePhotoIds),
          photoOrderLeftSquareBracketRightSquareBracket: d.photoOrder == null
              ? null
              : BuiltList(d.photoOrder!),
          trackStock: d.trackStock,
          stockQty: d.trackStock ? d.stockQty : null,
        );
        return map(r.data!.data);
      });

  @override
  Future<void> delete(int id) =>
      guardApi(() => _lapak.deleteOwnProduct(productId: id));

  @override
  Future<CatalogItem> setAvailability(int id, {required bool available}) =>
      guardApi(() async {
        final r = await _lapak.setOwnProductAvailability(
          productId: id,
          productAvailabilityBody: ProductAvailabilityBody(
            (b) => b.isAvailable = available,
          ),
        );
        return map(r.data!.data);
      });

  @override
  Future<Catalog> reorder(List<int> ids) => guardApi(() async {
    final r = await _lapak.reorderOwnProducts(
      productOrderBody: ProductOrderBody((b) => b.ids.replace(ids)),
    );
    return mapList(r.data!);
  });
}

/// Implementasi palsu di memori dengan aturan server E40–E45.
class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository(this._s);

  final FakeLapakStore _s;

  List<CatalogItem> get _items => _s.products;

  Catalog _snapshot() => Catalog(
    items: [..._items]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
  );

  int _index(int id) {
    final i = _items.indexWhere((p) => p.id == id);
    if (i < 0) throw FakeLapakStore.notFound;
    return i;
  }

  void _validate(CatalogDraft d) {
    final n = d.name.trim().length;
    if (n < CatalogRules.nameMin || n > CatalogRules.nameMax) {
      throw FakeLapakStore.invalid('name', 'Nama dagangan 2–60 huruf.');
    }
    if (d.price < CatalogRules.priceMin || d.price > CatalogRules.priceMax) {
      throw FakeLapakStore.invalid('price', 'Harga Rp100 sampai Rp10.000.000.');
    }
    final s = d.stockQty;
    if (d.trackStock && (s == null || s < 0 || s > CatalogRules.stockMax)) {
      throw FakeLapakStore.invalid('stock_qty', 'Isi jumlah stok 0–9.999.');
    }
  }

  List<CatalogPhoto> _newPhotos(List<String> paths) => [
    for (final p in paths) CatalogPhoto(id: _s.nextId(), url: p, thumbUrl: p),
  ];

  @override
  Future<Catalog> list() async {
    await _s.delay();
    return _snapshot();
  }

  @override
  Future<CatalogItem> create(CatalogDraft d) async {
    await _s.delay();
    _validate(d);
    if (_items.length >= 200) {
      throw FakeLapakStore.invalid(
        'products',
        'Dagangan sudah 200. Hapus yang tidak dijual lagi.',
        code: 'BATAS_TERCAPAI',
      );
    }
    if (d.newPhotoPaths.length > CatalogRules.maxPhotos) {
      throw FakeLapakStore.invalid(
        'photos',
        'Foto paling banyak 5.',
        code: 'BATAS_TERCAPAI',
      );
    }
    // Produk baru paling atas (AT2-05).
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(sortOrder: _items[i].sortOrder + 1);
    }
    final stock = d.trackStock ? d.stockQty : null;
    final item = CatalogItem(
      id: _s.nextId(),
      name: d.name.trim(),
      price: d.price,
      unit: d.unit,
      description: d.description,
      photos: _newPhotos(d.newPhotoPaths),
      isAvailable: !(d.trackStock && stock == 0),
      trackStock: d.trackStock,
      stockQty: stock,
      sortOrder: 1,
      updatedAt: DateTime.now(),
    );
    _items.add(item);
    return item;
  }

  @override
  Future<CatalogItem> update(
    int id,
    CatalogDraft d, {
    DateTime? updatedAt,
  }) async {
    await _s.delay();
    final i = _index(id);
    _validate(d);
    final old = _items[i];
    final kept = [
      for (final p in old.photos)
        if (!d.removePhotoIds.contains(p.id)) p,
    ];
    if (d.photoOrder != null) {
      kept.sort(
        (a, b) =>
            d.photoOrder!.indexOf(a.id).compareTo(d.photoOrder!.indexOf(b.id)),
      );
    }
    final photos = [...kept, ..._newPhotos(d.newPhotoPaths)];
    if (photos.length > CatalogRules.maxPhotos) {
      throw FakeLapakStore.invalid(
        'photos',
        'Foto paling banyak 5.',
        code: 'BATAS_TERCAPAI',
      );
    }
    final stock = d.trackStock ? d.stockQty : null;
    var available = old.isAvailable;
    if (d.trackStock && stock == 0) available = false; // AT2-06
    if (d.trackStock && (old.stockQty ?? 0) == 0 && (stock ?? 0) > 0) {
      available = true;
    }
    final next = old.copyWith(
      name: d.name.trim(),
      price: d.price,
      unit: () => d.unit,
      description: () => d.description,
      photos: photos,
      trackStock: d.trackStock,
      stockQty: () => stock,
      isAvailable: available,
      updatedByAdmin: false, // KPT-160: hilang saat pedagang mengubah
      updatedAt: DateTime.now(),
    );
    _items[i] = next;
    return next;
  }

  @override
  Future<void> delete(int id) async {
    await _s.delay();
    _items.removeAt(_index(id));
  }

  @override
  Future<CatalogItem> setAvailability(int id, {required bool available}) async {
    await _s.delay();
    final i = _index(id);
    final p = _items[i];
    if (available && p.trackStock && (p.stockQty ?? 0) == 0) {
      throw FakeLapakStore.invalid(
        'is_available',
        'Stok masih 0. Isi jumlah stok dulu.',
      );
    }
    final next = p.copyWith(isAvailable: available);
    _items[i] = next;
    return next;
  }

  @override
  Future<Catalog> reorder(List<int> ids) async {
    await _s.delay();
    final all = _items.map((p) => p.id).toSet();
    if (ids.length != all.length || !all.containsAll(ids)) {
      throw FakeLapakStore.invalid(
        'ids',
        'Urutan harus memuat semua dagangan, masing-masing sekali.',
      );
    }
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(sortOrder: ids.indexOf(_items[i].id) + 1);
    }
    return _snapshot();
  }
}
