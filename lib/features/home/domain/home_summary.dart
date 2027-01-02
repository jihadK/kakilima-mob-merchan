/// Status jualan lapak (STATUS_FLOW §3).
enum SellingState { offline, selling, resting }

/// Cara jualan saat sesi (STATUS_FLOW §3.1).
enum SaleMode { keliling, mangkal }

/// Alasan pin tidak terlihat pembeli (AT2-51, KPT-144).
enum UnseenReason { staleLocation, unansweredMove }

/// Alasan sesi diakhiri sistem/Admin (H28, E21 `last_session_end`).
enum EndReason { noLocation, scheduleOver, mangkalMax, admin, other }

/// Pemicu E24.
enum LocTrigger { periodic, manual, geofenceExit, geofenceEnter, appOpened }

/// Jawaban "Anda pindah tempat?" (E25).
enum MoveChoice { mangkalHere, keliling, stop }

/// Titik GPS HP.
class GeoPosition {
  const GeoPosition(this.lat, this.lng, {this.accuracyM});

  final double lat;
  final double lng;
  final int? accuracyM;
}

class ActiveSpot {
  const ActiveSpot({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    this.landmark,
  });

  final int id;
  final String name;
  final double lat;
  final double lng;
  final String? landmark;
}

/// Sesi jualan berjalan (E21 `session`).
class ActiveSession {
  const ActiveSession({
    required this.id,
    required this.startedAt,
    required this.state,
    required this.mode,
    required this.position,
    required this.locationAt,
    this.spot,
    this.geofenceRadiusM = 150,
    this.deliveryNow = false,
    this.deliveryToggleVisible = false,
    required this.autoEndAt,
    this.visibleToBuyers = true,
    this.hiddenReason,
    this.hiddenText,
    this.pendingMoveQuestion = false,
    this.otherDeviceActive = false,
    this.scheduleEndLabel,
  });

  final int id;
  final DateTime startedAt;
  final SellingState state;
  final SaleMode mode;
  final GeoPosition position;
  final DateTime locationAt;
  final ActiveSpot? spot;
  final int geofenceRadiusM;
  final bool deliveryNow;
  final bool deliveryToggleVisible;
  final DateTime autoEndAt;
  final bool visibleToBuyers;
  final UnseenReason? hiddenReason;

  /// Teks server, mis. "Pembeli belum bisa melihat Anda — lokasi belum terkirim."
  final String? hiddenText;
  final bool pendingMoveQuestion;
  final bool otherDeviceActive;

  /// "21.00" bila Mangkal di tempat berjadwal (app menyusun dari E46).
  final String? scheduleEndLabel;

  ActiveSession copyWith({
    SellingState? state,
    SaleMode? mode,
    GeoPosition? position,
    DateTime? locationAt,
    ActiveSpot? Function()? spot,
    bool? deliveryNow,
    bool? deliveryToggleVisible,
    DateTime? autoEndAt,
    bool? visibleToBuyers,
    UnseenReason? Function()? hiddenReason,
    String? Function()? hiddenText,
    bool? pendingMoveQuestion,
    bool? otherDeviceActive,
    String? Function()? scheduleEndLabel,
  }) => ActiveSession(
    id: id,
    startedAt: startedAt,
    state: state ?? this.state,
    mode: mode ?? this.mode,
    position: position ?? this.position,
    locationAt: locationAt ?? this.locationAt,
    spot: spot == null ? this.spot : spot(),
    geofenceRadiusM: geofenceRadiusM,
    deliveryNow: deliveryNow ?? this.deliveryNow,
    deliveryToggleVisible: deliveryToggleVisible ?? this.deliveryToggleVisible,
    autoEndAt: autoEndAt ?? this.autoEndAt,
    visibleToBuyers: visibleToBuyers ?? this.visibleToBuyers,
    hiddenReason: hiddenReason == null ? this.hiddenReason : hiddenReason(),
    hiddenText: hiddenText == null ? this.hiddenText : hiddenText(),
    pendingMoveQuestion: pendingMoveQuestion ?? this.pendingMoveQuestion,
    otherDeviceActive: otherDeviceActive ?? this.otherDeviceActive,
    scheduleEndLabel: scheduleEndLabel == null
        ? this.scheduleEndLabel
        : scheduleEndLabel(),
  );
}

/// Sesi terakhir yang diakhiri sistem/Admin dalam 12 jam (H28).
class SessionEnd {
  const SessionEnd({
    required this.reason,
    required this.endedAt,
    required this.text,
    this.spotName,
    this.lastLocationAt,
  });

  final EndReason reason;
  final DateTime endedAt;

  /// Kalimat server (cadangan bila app tidak menyusun sendiri).
  final String text;
  final String? spotName;
  final DateTime? lastLocationAt;
}

class CatalogSummary {
  const CatalogSummary({
    required this.available,
    required this.unavailable,
    this.hiddenByAdmin = 0,
    this.withoutPhoto = 0,
  });

  final int available;
  final int unavailable;
  final int hiddenByAdmin;
  final int withoutPhoto;

  int get total => available + unavailable;
}

class DeliveryInfo {
  const DeliveryInfo({
    required this.enabled,
    required this.fee,
    required this.radiusKm,
  });

  final bool enabled;
  final int fee;
  final double radiusKm;
}

/// Ringkasan Beranda (E21).
class HomeSummary {
  const HomeSummary({
    required this.state,
    this.session,
    this.lastEnd,
    required this.delivery,
    required this.products,
    this.spotsCount = 0,
    this.lastMode,
  });

  final SellingState state;
  final ActiveSession? session;
  final SessionEnd? lastEnd;
  final DeliveryInfo delivery;
  final CatalogSummary products;
  final int spotsCount;
  final SaleMode? lastMode;

  HomeSummary copyWith({
    SellingState? state,
    ActiveSession? Function()? session,
    SessionEnd? Function()? lastEnd,
    DeliveryInfo? delivery,
    CatalogSummary? products,
    int? spotsCount,
  }) => HomeSummary(
    state: state ?? this.state,
    session: session == null ? this.session : session(),
    lastEnd: lastEnd == null ? this.lastEnd : lastEnd(),
    delivery: delivery ?? this.delivery,
    products: products ?? this.products,
    spotsCount: spotsCount ?? this.spotsCount,
    lastMode: lastMode,
  );
}

/// Usulan tempat saat belum ada tempat tersimpan dalam radius.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.name,
    required this.lat,
    required this.lng,
  });

  /// Cadangan nama (server); app mengutamakan geocoder HP (KPT-148).
  final String name;
  final double lat;
  final double lng;
}

/// Hasil E22 Mulai Jualan.
class StartResult {
  const StartResult({
    required this.session,
    this.askJualanDiSini = false,
    this.suggestion,
    this.alreadyRunning = false,
  });

  final ActiveSession session;

  /// `needs_confirmation = JUALAN_DI_SINI` → lembar H16 (KPT-140).
  final bool askJualanDiSini;
  final PlaceSuggestion? suggestion;
  final bool alreadyRunning;
}

/// Hasil E23 Ganti mode.
class ModeResult {
  const ModeResult({
    required this.session,
    this.askMangkalDiSini = false,
    this.suggestion,
    this.spotCreated = false,
    this.spotReused = false,
    this.autoRemovedName,
  });

  final ActiveSession session;

  /// `needs_confirmation = MANGKAL_DI_SINI` → lembar H17; mode belum berubah.
  final bool askMangkalDiSini;
  final PlaceSuggestion? suggestion;
  final bool spotCreated;
  final bool spotReused;
  final String? autoRemovedName;
}

/// Hasil E24.
class LocationResult {
  const LocationResult({
    required this.accepted,
    required this.visibleToBuyers,
    this.hiddenReason,
    this.pendingMoveQuestion = false,
    required this.autoEndAt,
  });

  final bool accepted;
  final bool visibleToBuyers;
  final UnseenReason? hiddenReason;
  final bool pendingMoveQuestion;
  final DateTime autoEndAt;
}

/// Tempat baru dari lembar H16/H17 (E23 `new_spot`).
class NewPlace {
  const NewPlace({this.name, this.landmark});

  final String? name;
  final String? landmark;
}
