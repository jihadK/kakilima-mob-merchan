import 'package:kakilima_core/kakilima_core.dart';

import '../../features/account/domain/merchant_profile.dart';
import '../../features/catalog/domain/catalog_item.dart';
import '../../features/home/domain/home_summary.dart';
import '../../features/notifications/domain/merchant_notification.dart';
import '../../features/settings/domain/stall_settings.dart';
import '../../features/spots/domain/stall_spot.dart';

/// Data palsu bersama untuk semua repository palsu (KPT-150): satu lapak
/// contoh dari mockup 24 ("Bakso Pak Darto"). Hanya di memori, hilang saat
/// app ditutup. Tidak pernah dipakai bila token pedagang sudah ada.
///
/// Foto contoh memakai skema `sample:<jenis>` yang digambar sebagai ilustrasi
/// makanan oleh `ProductImage` (tanpa jaringan).
class FakeLapakStore {
  FakeLapakStore({this.latency = const Duration(milliseconds: 350)});

  /// Katalog kosong (keadaan "Belum ada dagangan").
  FakeLapakStore.empty({this.latency = Duration.zero}) {
    products.clear();
    spots.clear();
  }

  final Duration latency;

  Future<void> delay() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  int _seq = 1000;
  int nextId() => ++_seq;

  final profile = const MerchantProfile(
    name: 'Darto',
    phoneLabel: '0812-3456-7890',
    businessName: 'Bakso Pak Darto',
    categoryName: 'Bakso & Mie Ayam',
    sellerTypeLabel: 'Keliling & Mangkal',
    verified: true,
    verificationLabel: 'Terverifikasi',
  );

  /// Tipe lapak KEDUANYA → sesi pertama Mangkal (AT2-32).
  SaleMode? lastMode;

  final products = <CatalogItem>[
    const CatalogItem(
      id: 901,
      name: 'Bakso urat',
      price: 15000,
      unit: 'mangkuk',
      description: 'Isi 5 butir urat, kuah sapi.',
      photos: [
        CatalogPhoto(
          id: 77,
          url: 'sample:bakso-urat',
          thumbUrl: 'sample:bakso-urat',
        ),
      ],
      sortOrder: 1,
    ),
    const CatalogItem(
      id: 902,
      name: 'Bakso telur',
      price: 17000,
      unit: 'mangkuk',
      photos: [
        CatalogPhoto(
          id: 78,
          url: 'sample:bakso-telur',
          thumbUrl: 'sample:bakso-telur',
        ),
      ],
      trackStock: true,
      stockQty: 12,
      sortOrder: 2,
      updatedByAdmin: true,
    ),
    const CatalogItem(
      id: 903,
      name: 'Mie ayam bakso',
      price: 13000,
      unit: 'porsi',
      photos: [
        CatalogPhoto(
          id: 79,
          url: 'sample:mie-ayam',
          thumbUrl: 'sample:mie-ayam',
        ),
      ],
      sortOrder: 3,
    ),
    const CatalogItem(
      id: 904,
      name: 'Bakwan sayur',
      price: 1000,
      unit: 'biji',
      sortOrder: 4,
    ),
    const CatalogItem(
      id: 905,
      name: 'Es teh manis',
      price: 4000,
      unit: 'gelas',
      photos: [
        CatalogPhoto(id: 80, url: 'sample:es-teh', thumbUrl: 'sample:es-teh'),
      ],
      isAvailable: false,
      trackStock: true,
      stockQty: 0,
      sortOrder: 5,
    ),
    const CatalogItem(
      id: 906,
      name: 'Paket hemat 10 bakso',
      price: 1000,
      unit: 'paket',
      photos: [
        CatalogPhoto(id: 81, url: 'sample:paket', thumbUrl: 'sample:paket'),
      ],
      sortOrder: 6,
      hiddenByAdmin: HiddenByAdmin(
        reason: 'Harga tidak wajar',
        note: 'Harga per paket terlalu murah, mohon diperbaiki.',
      ),
    ),
  ];

  final spots = <StallSpot>[
    StallSpot(
      id: 210,
      name: 'Depan SDN 3 Sukajadi',
      lat: -6.8902,
      lng: 107.593,
      address: 'Jl. Sukajadi No. 12',
      landmark: 'Sebelah warung Bu Ani',
      areaLabel: 'Sukajadi',
      isPrimary: true,
      lastUsedAt: DateTime.utc(2026, 12, 31, 9, 2),
      schedules: const [
        ScheduleRow(
          days: {1, 2, 3, 4, 5},
          start: KlTime(6, 0),
          end: KlTime(10, 0),
        ),
      ],
    ),
    StallSpot(
      id: 211,
      name: 'Pasar Malam Sederhana',
      lat: -6.8811,
      lng: 107.6012,
      landmark: 'Pintu timur, dekat parkir motor',
      areaLabel: 'Sukagalih',
      lastUsedAt: DateTime.utc(2026, 12, 27, 11),
      schedules: const [
        ScheduleRow(days: {6}, start: KlTime(18, 0), end: KlTime(2, 0)),
      ],
      updatedByAdmin: true,
    ),
    StallSpot(
      id: 212,
      name: 'Gang Mawar',
      lat: -6.8755,
      lng: 107.588,
      areaLabel: 'Cipedes',
      lastUsedAt: DateTime.utc(2026, 11, 3, 4),
    ),
  ];

  StallSettings settings = const StallSettings(
    businessName: 'Bakso Pak Darto',
    categoryName: 'Bakso & Mie Ayam',
    sellerTypeLabel: 'Keliling & Mangkal',
    deliveryEnabled: true,
    deliveryFee: 5000,
    deliveryRadiusKm: null,
    deliveryRadiusDefaultKm: 2,
    showContact: true,
    stallPhotoUrl: 'sample:lapak',
  );

  ActiveSession? session;
  SessionEnd? lastEnd;

  final notifications = <MerchantNotification>[
    MerchantNotification(
      id: 'n1',
      kind: NotificationKinds.productHidden,
      title: 'Dagangan disembunyikan Admin',
      body: 'Paket hemat 10 bakso: Harga tidak wajar.',
      screen: 'SELLER_PRODUCTS',
      createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
    ),
    MerchantNotification(
      id: 'n2',
      kind: NotificationKinds.updatedByAdmin,
      title: 'Lapak Anda diperbarui Admin',
      body: 'Admin mengubah dagangan dan tempat mangkal.',
      screen: 'SELLER_PRODUCTS',
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    MerchantNotification(
      id: 'n3',
      kind: NotificationKinds.sessionAutoEnded,
      title: 'Sesi jualan diakhiri',
      body: 'Sudah lama tanpa kabar lokasi. Tekan Mulai Jualan bila masih berjualan.',
      screen: 'SELLER_HOME',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
      readAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    MerchantNotification(
      id: 'n4',
      kind: NotificationKinds.sessionStoppedByAdmin,
      title: 'Sesi jualan dihentikan Admin',
      body: 'Hubungi Admin bila ada pertanyaan.',
      screen: 'SELLER_HOME',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      readAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  CatalogSummary get productsSummary {
    final list = Catalog(items: products);
    return CatalogSummary(
      available: list.available,
      unavailable: list.unavailable,
      hiddenByAdmin: list.hiddenByAdmin,
      withoutPhoto: list.withoutPhoto,
    );
  }

  DeliveryInfo get homeDelivery => DeliveryInfo(
    enabled: settings.deliveryEnabled,
    fee: settings.deliveryFee,
    radiusKm: settings.effectiveRadiusKm,
  );

  /// Galat 422 bentuk server.
  static KlApiException invalid(String field, String message, {String? code}) =>
      KlApiException(
        kind: KlErrorKind.validation,
        message: 'Periksa kembali isian Anda.',
        statusCode: 422,
        code: code ?? 'DATA_TIDAK_VALID',
        fieldErrors: {
          field: [message],
        },
      );

  static const notFound = KlApiException(
    kind: KlErrorKind.notFound,
    message: 'Data tidak ditemukan.',
    statusCode: 404,
    code: 'TIDAK_DITEMUKAN',
  );
}
