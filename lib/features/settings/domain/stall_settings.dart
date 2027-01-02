/// Pengaturan Lapak (E51 `SellerSettings`). Nama usaha, kategori, dan tipe
/// lapak hanya dibaca — diubah lewat Admin (KPT-138).
class StallSettings {
  const StallSettings({
    required this.businessName,
    required this.categoryName,
    required this.sellerTypeLabel,
    required this.deliveryEnabled,
    required this.deliveryFee,
    required this.deliveryRadiusKm,
    required this.deliveryRadiusDefaultKm,
    required this.showContact,
    this.stallPhotoUrl,
    this.updatedByAdmin = false,
    this.timezoneLabel = 'WIB',
  });

  final String businessName;
  final String categoryName;
  final String sellerTypeLabel;
  final bool deliveryEnabled;
  final int deliveryFee;

  /// Null = pakai parameter bawaan [deliveryRadiusDefaultKm].
  final double? deliveryRadiusKm;
  final double deliveryRadiusDefaultKm;
  final bool showContact;

  /// Salinan publik 640 px (KPT-158); null = lapak jalur A belum berfoto (KPT-165).
  final String? stallPhotoUrl;
  final bool updatedByAdmin;
  final String timezoneLabel;

  double get effectiveRadiusKm => deliveryRadiusKm ?? deliveryRadiusDefaultKm;

  StallSettings apply(SettingsPatch p) => StallSettings(
    businessName: businessName,
    categoryName: categoryName,
    sellerTypeLabel: sellerTypeLabel,
    deliveryEnabled: p.deliveryEnabled ?? deliveryEnabled,
    deliveryFee: p.deliveryFee ?? deliveryFee,
    deliveryRadiusKm: p.setRadius ? p.deliveryRadiusKm : deliveryRadiusKm,
    deliveryRadiusDefaultKm: deliveryRadiusDefaultKm,
    showContact: p.showContact ?? showContact,
    stallPhotoUrl: stallPhotoUrl,
    updatedByAdmin: updatedByAdmin,
    timezoneLabel: timezoneLabel,
  );

  StallSettings withPhoto(String url) => StallSettings(
    businessName: businessName,
    categoryName: categoryName,
    sellerTypeLabel: sellerTypeLabel,
    deliveryEnabled: deliveryEnabled,
    deliveryFee: deliveryFee,
    deliveryRadiusKm: deliveryRadiusKm,
    deliveryRadiusDefaultKm: deliveryRadiusDefaultKm,
    showContact: showContact,
    stallPhotoUrl: url,
    updatedByAdmin: updatedByAdmin,
    timezoneLabel: timezoneLabel,
  );
}

/// E51 PATCH satu field (simpan langsung).
class SettingsPatch {
  const SettingsPatch({
    this.deliveryEnabled,
    this.deliveryFee,
    this.deliveryRadiusKm,
    this.setRadius = false,
    this.showContact,
  });

  const SettingsPatch.radius(double? km)
    : deliveryEnabled = null,
      deliveryFee = null,
      deliveryRadiusKm = km,
      setRadius = true,
      showContact = null;

  final bool? deliveryEnabled;
  final int? deliveryFee;
  final double? deliveryRadiusKm;

  /// True = [deliveryRadiusKm] dikirim (null = kembali ke bawaan).
  final bool setRadius;
  final bool? showContact;

  /// Kunci antrean ulang: satu field per patch.
  String get field => deliveryEnabled != null
      ? 'delivery_enabled'
      : deliveryFee != null
      ? 'delivery_fee'
      : setRadius
      ? 'delivery_radius_km'
      : 'show_contact';
}

abstract final class SettingsRules {
  static const feeMax = 50000;
  static const feeChips = [0, 2000, 3000, 5000];
  static const radiusChips = [1.0, 2.0, 3.0, 5.0];
  static const radiusMin = 0.5;
  static const radiusMax = 10.0;
  static const radiusStep = 0.5;
}
