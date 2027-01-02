import 'package:kakilima_core/kakilima_core.dart';

/// Satu baris jadwal tempat (E50). Jam setempat lapak (BR-WKT-02);
/// `end <= start` = melewati tengah malam (KPT-142), `start == end` ditolak (KPT-161).
class ScheduleRow {
  const ScheduleRow({
    required this.days,
    required this.start,
    required this.end,
  });

  /// ISO 1 = Senin … 7 = Minggu.
  final Set<int> days;
  final KlTime start;
  final KlTime end;

  bool get crossesMidnight => end.compareTo(start) < 0;
  bool get zeroLength => end == start;

  ScheduleRow copyWith({Set<int>? days, KlTime? start, KlTime? end}) =>
      ScheduleRow(
        days: days ?? this.days,
        start: start ?? this.start,
        end: end ?? this.end,
      );

  /// Rentang menit dalam satu minggu (Senin 00.00 = 0); Minggu malam lewat
  /// tengah malam berlanjut ke Senin pagi (dipecah dua).
  Iterable<(int, int)> weekRanges() sync* {
    const week = 7 * 24 * 60;
    final len = crossesMidnight
        ? (24 * 60 - start.minutes) + end.minutes
        : end.minutes - start.minutes;
    for (final d in days) {
      final s = (d - 1) * 24 * 60 + start.minutes;
      final e = s + len;
      if (e <= week) {
        yield (s, e);
      } else {
        yield (s, week);
        yield (0, e - week);
      }
    }
  }
}

/// Hari (ISO) tempat dua baris jadwal bertumpuk — hari mulainya jam yang
/// bertumpuk (aturan E50 AT2-13); null bila tidak ada. Bersentuhan
/// (selesai 10.00, mulai 10.00) tidak bertumpuk.
int? findScheduleOverlapDay(List<ScheduleRow> rows) {
  final ranges = <(int, int)>[];
  for (final r in rows) {
    if (r.days.isEmpty || r.zeroLength) continue;
    final own = r.weekRanges().toList();
    for (final a in own) {
      for (final b in ranges) {
        final s = a.$1 > b.$1 ? a.$1 : b.$1;
        final e = a.$2 < b.$2 ? a.$2 : b.$2;
        if (s < e) return s ~/ (24 * 60) + 1;
      }
    }
    ranges.addAll(own);
  }
  return null;
}

/// Tempat mangkal milik sendiri (E46 `OwnSpot`).
class StallSpot {
  const StallSpot({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    this.address,
    this.landmark,
    this.photoUrl,
    this.areaLabel,
    this.isPrimary = false,
    this.isCurrent = false,
    this.lastUsedAt,
    this.schedules = const [],
    this.scheduleLabel,
    this.updatedByAdmin = false,
    this.updatedAt,
  });

  final int id;
  final String name;
  final double lat;
  final double lng;
  final String? address;
  final String? landmark;
  final String? photoUrl;
  final String? areaLabel;
  final bool isPrimary;
  final bool isCurrent;
  final DateTime? lastUsedAt;
  final List<ScheduleRow> schedules;

  /// Ringkasan dari server, mis. "Sen–Jum 16.00–21.00 · Sab 18.00–02.00".
  /// Null → app menyusun sendiri.
  final String? scheduleLabel;
  final bool updatedByAdmin;
  final DateTime? updatedAt;

  StallSpot copyWith({
    String? name,
    String? Function()? landmark,
    String? Function()? photoUrl,
    bool? isPrimary,
    bool? isCurrent,
    DateTime? lastUsedAt,
    List<ScheduleRow>? schedules,
    String? Function()? scheduleLabel,
    DateTime? updatedAt,
    bool? updatedByAdmin,
  }) => StallSpot(
    id: id,
    name: name ?? this.name,
    lat: lat,
    lng: lng,
    address: address,
    landmark: landmark == null ? this.landmark : landmark(),
    photoUrl: photoUrl == null ? this.photoUrl : photoUrl(),
    areaLabel: areaLabel,
    isPrimary: isPrimary ?? this.isPrimary,
    isCurrent: isCurrent ?? this.isCurrent,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    schedules: schedules ?? this.schedules,
    scheduleLabel: scheduleLabel == null ? this.scheduleLabel : scheduleLabel(),
    updatedAt: updatedAt ?? this.updatedAt,
    updatedByAdmin: updatedByAdmin ?? this.updatedByAdmin,
  );
}

/// Calon tempat yang akan diganti otomatis saat penuh (KPT-139).
class StallSpotRef {
  const StallSpotRef({required this.id, required this.name});

  final int id;
  final String name;
}

/// E46: daftar + batas + calon pengganti.
class StallSpotList {
  const StallSpotList({
    required this.items,
    this.max = 10,
    this.replaceCandidate,
    this.timezoneLabel = 'WIB',
  });

  final List<StallSpot> items;
  final int max;
  final StallSpotRef? replaceCandidate;
  final String timezoneLabel;

  bool get full => items.length >= max;

  /// Urut tampilan H25: sedang dipakai, utama, lalu terakhir dipakai terbaru.
  List<StallSpot> get sorted {
    int rank(StallSpot s) => s.isCurrent ? 0 : (s.isPrimary ? 1 : 2);
    return [...items]..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      if (r != 0) return r;
      final la = a.lastUsedAt, lb = b.lastUsedAt;
      if (la == null && lb == null) return 0;
      if (la == null) return 1;
      if (lb == null) return -1;
      return lb.compareTo(la);
    });
  }
}

/// Hasil E47 (tambah dari lokasi).
class StallSpotSaved {
  const StallSpotSaved({
    required this.spot,
    this.reusedExisting = false,
    this.autoRemoved,
  });

  final StallSpot spot;
  final bool reusedExisting;
  final StallSpotRef? autoRemoved;
}

/// Hasil E50 (ganti jadwal) + peringatan tumpuk beda tempat.
class ScheduleSaveResult {
  const ScheduleSaveResult({required this.spot, this.warnings = const []});

  final StallSpot spot;

  /// Pesan server, mis. "Minggu bertumpuk dengan jadwal di Depan SDN 3 (18.00–02.00)."
  final List<String> warnings;
}

/// Isian E48 (hanya yang berubah dikirim).
class SpotUpdate {
  const SpotUpdate({
    this.name,
    this.landmark,
    this.photoPath,
    this.removePhoto = false,
    this.makePrimary = false,
  });

  final String? name;

  /// '' = hapus patokan.
  final String? landmark;
  final String? photoPath;
  final bool removePhoto;
  final bool makePrimary;

  bool get isEmpty =>
      name == null &&
      landmark == null &&
      photoPath == null &&
      !removePhoto &&
      !makePrimary;
}
