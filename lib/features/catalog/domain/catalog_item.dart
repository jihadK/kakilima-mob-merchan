import 'package:kakilima_core/kakilima_core.dart';

/// Foto dagangan (salinan publik 640/160 px, AT2-26).
class CatalogPhoto {
  const CatalogPhoto({
    required this.id,
    required this.url,
    required this.thumbUrl,
  });

  final int id;
  final String url;
  final String thumbUrl;
}

/// Produk disembunyikan Admin (AT2-08): alasan + catatan.
class HiddenByAdmin {
  const HiddenByAdmin({required this.reason, this.note});

  final String reason;
  final String? note;
}

/// Dagangan milik sendiri (E40 `OwnProduct`).
class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.name,
    required this.price,
    this.unit,
    this.description,
    this.photos = const [],
    this.isAvailable = true,
    this.trackStock = false,
    this.stockQty,
    this.sortOrder = 0,
    this.hiddenByAdmin,
    this.updatedByAdmin = false,
    this.updatedAt,
  });

  final int id;
  final String name;

  /// Rupiah bulat.
  final int price;
  final String? unit;
  final String? description;
  final List<CatalogPhoto> photos;
  final bool isAvailable;
  final bool trackStock;
  final int? stockQty;
  final int sortOrder;
  final HiddenByAdmin? hiddenByAdmin;
  final bool updatedByAdmin;

  /// Kunci optimistik E42.
  final DateTime? updatedAt;

  String get priceLabel => formatRupiah(price);
  bool get hasPhoto => photos.isNotEmpty;
  String? get thumbUrl => photos.isEmpty ? null : photos.first.thumbUrl;

  CatalogItem copyWith({
    String? name,
    int? price,
    String? Function()? unit,
    String? Function()? description,
    List<CatalogPhoto>? photos,
    bool? isAvailable,
    bool? trackStock,
    int? Function()? stockQty,
    int? sortOrder,
    HiddenByAdmin? Function()? hiddenByAdmin,
    bool? updatedByAdmin,
    DateTime? updatedAt,
  }) => CatalogItem(
    id: id,
    name: name ?? this.name,
    price: price ?? this.price,
    unit: unit == null ? this.unit : unit(),
    description: description == null ? this.description : description(),
    photos: photos ?? this.photos,
    isAvailable: isAvailable ?? this.isAvailable,
    trackStock: trackStock ?? this.trackStock,
    stockQty: stockQty == null ? this.stockQty : stockQty(),
    sortOrder: sortOrder ?? this.sortOrder,
    hiddenByAdmin: hiddenByAdmin == null ? this.hiddenByAdmin : hiddenByAdmin(),
    updatedByAdmin: updatedByAdmin ?? this.updatedByAdmin,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// Katalog milik sendiri, urut `sort_order` (AT2-05).
class Catalog {
  const Catalog({required this.items, this.max = 200});

  final List<CatalogItem> items;
  final int max;

  int get available => items.where((p) => p.isAvailable).length;
  int get unavailable => items.length - available;
  int get withoutPhoto => items.where((p) => !p.hasPhoto).length;
  int get hiddenByAdmin => items.where((p) => p.hiddenByAdmin != null).length;
}

/// Isian formulir H23 (E41 / E42).
class CatalogDraft {
  const CatalogDraft({
    required this.name,
    required this.price,
    this.unit,
    this.description,
    this.newPhotoPaths = const [],
    this.removePhotoIds = const [],
    this.photoOrder,
    this.trackStock = false,
    this.stockQty,
  });

  final String name;
  final int price;
  final String? unit;
  final String? description;

  /// Berkas foto baru (sudah dikompres di HP), ditambahkan di belakang.
  final List<String> newPhotoPaths;
  final List<int> removePhotoIds;

  /// Urutan foto lama yang tersisa (foto pertama = utama).
  final List<int>? photoOrder;
  final bool trackStock;
  final int? stockQty;
}

/// Batas isian sesuai spec E41/E42 (pesan galat tetap dari server).
abstract final class CatalogRules {
  static const nameMin = 2;
  static const nameMax = 60;
  static const priceMin = 100;
  static const priceMax = 10000000;
  static const descriptionMax = 300;
  static const unitMax = 20;
  static const stockMax = 9999;
  static const maxPhotos = 5;

  /// Satuan saran (SPEC H23).
  static const unitSuggestions = [
    'porsi',
    'mangkuk',
    'bungkus',
    'gelas',
    'ikat',
    'kg',
  ];
}
