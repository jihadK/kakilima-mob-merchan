import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/data_source.dart';
import '../../../common/fake/fake_lapak_store.dart';
import '../domain/stall_spot.dart';

/// Tempat mangkal milik sendiri + jadwal (E46–E50).
abstract interface class SpotRepository {
  Future<StallSpotList> list();

  /// E47 dari lokasi sekarang (AT2-10c).
  Future<StallSpotSaved> create({
    required double lat,
    required double lng,
    String? name,
    String? address,
    String? landmark,
    String? photoPath,
  });
  Future<StallSpot> update(int id, SpotUpdate u, {DateTime? updatedAt});
  Future<void> delete(int id);
  Future<ScheduleSaveResult> replaceSchedules(
    int id,
    List<ScheduleRow> rows, {
    DateTime? updatedAt,
  });
}

final spotRepositoryProvider = Provider<SpotRepository>(
  (ref) => ref.watch(useFakeSellerDataProvider)
      ? FakeSpotRepository(ref.watch(fakeLapakStoreProvider))
      : ApiSpotRepository(ref.watch(klApiProvider)),
);

class ApiSpotRepository implements SpotRepository {
  ApiSpotRepository(this._api);

  final KakilimaApi _api;

  LapakApi get _lapak => _api.getLapakApi();

  static StallSpot map(OwnSpot s) => StallSpot(
    id: s.id,
    name: s.name,
    lat: s.lat.toDouble(),
    lng: s.lng.toDouble(),
    address: s.address,
    landmark: s.landmark,
    photoUrl: s.photoUrl,
    areaLabel: s.areaLabel,
    isPrimary: s.isPrimary,
    isCurrent: s.isCurrent,
    lastUsedAt: s.lastUsedAt,
    schedules: [
      for (final r in s.schedules)
        ScheduleRow(
          days: r.days.toSet(),
          start: KlTime.tryParse(r.start) ?? const KlTime(0, 0),
          end: KlTime.tryParse(r.end) ?? const KlTime(0, 0),
        ),
    ],
    scheduleLabel: s.scheduleLabel,
    updatedByAdmin: s.updatedByAdmin,
    updatedAt: s.updatedAt,
  );

  @override
  Future<StallSpotList> list() => guardApi(() async {
    final r = (await _lapak.listOwnSpots()).data!;
    final c = r.meta.replaceCandidate;
    return StallSpotList(
      items: r.data.map(map).toList(),
      max: r.meta.max,
      replaceCandidate: c == null ? null : StallSpotRef(id: c.id, name: c.name),
      timezoneLabel: klWireName(r.meta.timezoneLabel),
    );
  });

  @override
  Future<StallSpotSaved> create({
    required double lat,
    required double lng,
    String? name,
    String? address,
    String? landmark,
    String? photoPath,
  }) => guardApi(() async {
    final r = (await _lapak.createOwnSpot(
      lat: lat,
      lng: lng,
      name: name,
      address: address,
      landmark: landmark,
      photo: photoPath == null ? null : await photoPart(photoPath),
    )).data!.data;
    final removed = r.spotAutoRemoved;
    return StallSpotSaved(
      spot: map(r.spot),
      reusedExisting: r.reusedExisting,
      autoRemoved: removed == null
          ? null
          : StallSpotRef(id: removed.id, name: removed.name),
    );
  });

  @override
  Future<StallSpot> update(int id, SpotUpdate u, {DateTime? updatedAt}) =>
      guardApi(() async {
        final r = await _lapak.updateOwnSpot(
          spotId: id,
          updatedAt: updatedAt,
          name: u.name,
          landmark: u.landmark,
          photo: u.photoPath == null ? null : await photoPart(u.photoPath!),
          removePhoto: u.removePhoto ? true : null,
          isPrimary: u.makePrimary ? true : null,
        );
        return map(r.data!.data);
      });

  @override
  Future<void> delete(int id) =>
      guardApi(() => _lapak.deleteOwnSpot(spotId: id));

  @override
  Future<ScheduleSaveResult> replaceSchedules(
    int id,
    List<ScheduleRow> rows, {
    DateTime? updatedAt,
  }) => guardApi(() async {
    final body = SpotSchedulesBody(
      (b) => b
        ..updatedAt = updatedAt
        ..schedules.replace([
          for (final r in rows)
            SpotScheduleInput(
              (s) => s
                ..days.replace((r.days.toList()..sort()))
                ..start = r.start.wire
                ..end = r.end.wire,
            ),
        ]),
    );
    final r = (await _lapak.replaceOwnSpotSchedules(
      spotId: id,
      spotSchedulesBody: body,
    )).data!.data;
    return ScheduleSaveResult(
      spot: map(r.spot),
      warnings: r.warnings.map((w) => w.message).toList(),
    );
  });
}

/// Palsu di memori dengan aturan AT2-10..16 & E50.
class FakeSpotRepository implements SpotRepository {
  FakeSpotRepository(this._s);

  final FakeLapakStore _s;

  static const radiusM = 150.0;
  static const max = 10;

  List<StallSpot> get _items => _s.spots;

  int _index(int id) {
    final i = _items.indexWhere((p) => p.id == id);
    if (i < 0) throw FakeLapakStore.notFound;
    return i;
  }

  /// Tempat bukan utama, tanpa jadwal, tidak dipakai, paling lama tidak dipakai.
  StallSpot? get replaceCandidate {
    final c = _items
        .where((s) => !s.isPrimary && s.schedules.isEmpty && !s.isCurrent)
        .toList();
    if (c.isEmpty) return null;
    c.sort(
      (a, b) => (a.lastUsedAt ?? DateTime(2000)).compareTo(
        b.lastUsedAt ?? DateTime(2000),
      ),
    );
    return c.first;
  }

  static double distanceM(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(lat2 - lat1);
    final dLng = rad(lng2 - lng1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }

  StallSpot? nearest(double lat, double lng) {
    StallSpot? best;
    var bestD = double.infinity;
    for (final s in _items) {
      final d = distanceM(lat, lng, s.lat, s.lng);
      if (d <= radiusM && d < bestD) {
        best = s;
        bestD = d;
      }
    }
    return best;
  }

  StallSpotList _snapshot() {
    final c = _items.length >= max ? replaceCandidate : null;
    return StallSpotList(
      items: [..._items],
      max: max,
      replaceCandidate: c == null ? null : StallSpotRef(id: c.id, name: c.name),
    );
  }

  @override
  Future<StallSpotList> list() async {
    await _s.delay();
    return _snapshot();
  }

  /// Dipakai juga oleh sesi palsu (E23 `new_spot`, E25).
  StallSpotSaved createNow({
    required double lat,
    required double lng,
    String? name,
    String? address,
    String? landmark,
    String? photoPath,
  }) {
    final existing = nearest(lat, lng);
    if (existing != null) {
      return StallSpotSaved(spot: existing, reusedExisting: true);
    }
    StallSpotRef? removed;
    if (_items.length >= max) {
      final c = replaceCandidate;
      if (c == null) {
        throw FakeLapakStore.invalid(
          'spot',
          'Semua tempat punya jadwal. Hapus satu tempat dulu.',
          code: 'BATAS_TERCAPAI',
        );
      }
      _items.removeWhere((s) => s.id == c.id);
      removed = StallSpotRef(id: c.id, name: c.name);
    }
    final trimmed = name?.trim() ?? '';
    final spot = StallSpot(
      id: _s.nextId(),
      name: trimmed.isNotEmpty ? trimmed : 'Tempat jualan ${_items.length + 1}',
      lat: lat,
      lng: lng,
      address: address,
      landmark: (landmark?.trim().isEmpty ?? true) ? null : landmark!.trim(),
      photoUrl: photoPath,
      isPrimary: _items.isEmpty,
      lastUsedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _items.add(spot);
    return StallSpotSaved(spot: spot, autoRemoved: removed);
  }

  @override
  Future<StallSpotSaved> create({
    required double lat,
    required double lng,
    String? name,
    String? address,
    String? landmark,
    String? photoPath,
  }) async {
    await _s.delay();
    return createNow(
      lat: lat,
      lng: lng,
      name: name,
      address: address,
      landmark: landmark,
      photoPath: photoPath,
    );
  }

  @override
  Future<StallSpot> update(int id, SpotUpdate u, {DateTime? updatedAt}) async {
    await _s.delay();
    final i = _index(id);
    final name = u.name?.trim();
    if (name != null && (name.length < 2 || name.length > 60)) {
      throw FakeLapakStore.invalid('name', 'Nama tempat 2–60 huruf.');
    }
    if (u.makePrimary) {
      for (var j = 0; j < _items.length; j++) {
        if (_items[j].isPrimary) {
          _items[j] = _items[j].copyWith(isPrimary: false);
        }
      }
    }
    final old = _items[i];
    final next = old.copyWith(
      name: name,
      landmark: u.landmark == null
          ? null
          : () => u.landmark!.trim().isEmpty ? null : u.landmark!.trim(),
      photoUrl: u.removePhoto
          ? () => null
          : (u.photoPath == null ? null : () => u.photoPath),
      isPrimary: u.makePrimary ? true : old.isPrimary,
      updatedByAdmin: false,
      updatedAt: DateTime.now(),
    );
    _items[i] = next;
    return next;
  }

  @override
  Future<void> delete(int id) async {
    await _s.delay();
    final i = _index(id);
    final s = _items[i];
    if (s.isCurrent) {
      throw const KlApiException(
        kind: KlErrorKind.conflict,
        message: 'Tempat ini sedang Anda pakai. Ganti tempat dulu.',
        statusCode: 409,
        code: 'TEMPAT_SEDANG_DIPAKAI',
      );
    }
    _items.removeAt(i);
    if (s.isPrimary && _items.isNotEmpty) {
      final j = _items.indexOf(
        _items.reduce(
          (a, b) =>
              (a.lastUsedAt ?? DateTime(2000)).isAfter(
                b.lastUsedAt ?? DateTime(2000),
              )
              ? a
              : b,
        ),
      );
      _items[j] = _items[j].copyWith(isPrimary: true);
    }
  }

  @override
  Future<ScheduleSaveResult> replaceSchedules(
    int id,
    List<ScheduleRow> rows, {
    DateTime? updatedAt,
  }) async {
    await _s.delay();
    final i = _index(id);
    if (rows.any((r) => r.zeroLength)) {
      throw FakeLapakStore.invalid(
        'schedules',
        'Jam mulai dan selesai tidak boleh sama.',
      );
    }
    final day = findScheduleOverlapDay(rows);
    if (day != null) {
      throw FakeLapakStore.invalid(
        'schedules',
        'Jam bertumpuk pada hari ${_dayName(day)}.',
      );
    }
    final warnings = <String>[];
    for (final other in _items) {
      if (other.id == id) continue;
      for (final o in other.schedules) {
        for (final r in rows) {
          final d = findScheduleOverlapDay([r, o]);
          if (d != null) {
            warnings.add(
              '${_dayName(d)} bertumpuk dengan jadwal di ${other.name} '
              '(${o.start.label}–${o.end.label}).',
            );
          }
        }
      }
    }
    final next = _items[i].copyWith(
      schedules: rows,
      scheduleLabel: () => null,
      updatedAt: DateTime.now(),
    );
    _items[i] = next;
    return ScheduleSaveResult(spot: next, warnings: warnings.toSet().toList());
  }

  static String _dayName(int d) => const [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ][d - 1];
}
