import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/data_source.dart';
import '../../../common/fake/fake_lapak_store.dart';
import '../../spots/data/spot_repository.dart';
import '../domain/home_summary.dart';

/// Beranda & sesi jualan (E21–E29).
abstract interface class SessionRepository {
  Future<HomeSummary> home();
  Future<StartResult> start(GeoPosition pos, {String? deviceName});
  Future<ModeResult> changeMode(
    SaleMode mode,
    GeoPosition pos, {
    int? spotId,
    NewPlace? newSpot,
  });
  Future<LocationResult> reportLocation(
    GeoPosition pos,
    LocTrigger trigger, {
    DateTime? recordedAt,
  });

  /// Null = sesi berakhir (Berhenti Jualan).
  Future<ActiveSession?> answerMove(MoveChoice answer, GeoPosition? pos);
  Future<ActiveSession> pause();
  Future<ActiveSession> resume({GeoPosition? pos});
  Future<void> stop({GeoPosition? pos});
  Future<ActiveSession> setDeliveryNow({required bool available});
}

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => ref.watch(useFakeSellerDataProvider)
      ? FakeSessionRepository(ref.watch(fakeLapakStoreProvider))
      : ApiSessionRepository(ref.watch(klApiProvider)),
);

class ApiSessionRepository implements SessionRepository {
  ApiSessionRepository(this._api);

  final KakilimaApi _api;

  SesiJualanApi get _sesi => _api.getSesiJualanApi();

  static ActiveSession mapSession(SellingSession s) => ActiveSession(
    id: s.id,
    startedAt: s.startedAt,
    state: s.sellingStatus == SellingSessionSellingStatusEnum.ISTIRAHAT
        ? SellingState.resting
        : SellingState.selling,
    mode: s.sellingMode == SellingMode.MANGKAL
        ? SaleMode.mangkal
        : SaleMode.keliling,
    position: GeoPosition(s.position.lat.toDouble(), s.position.lng.toDouble()),
    locationAt: s.locationAt,
    spot: s.spot == null
        ? null
        : ActiveSpot(
            id: s.spot!.id,
            name: s.spot!.name,
            landmark: s.spot!.landmark,
            lat: s.spot!.lat.toDouble(),
            lng: s.spot!.lng.toDouble(),
          ),
    geofenceRadiusM: s.geofenceRadiusM,
    deliveryNow: s.deliveryAvailableNow,
    deliveryToggleVisible: s.deliveryToggleVisible,
    autoEndAt: s.autoEndAt,
    visibleToBuyers: s.visibleToBuyers,
    hiddenReason: _hidden(s.hiddenReason),
    hiddenText: s.hiddenText,
    pendingMoveQuestion: s.pendingQuestion == PendingQuestion.PINDAH_TEMPAT,
    otherDeviceActive: s.otherDeviceActive,
  );

  static UnseenReason? _hidden(HiddenReason? r) => switch (r) {
    HiddenReason.LOKASI_LAMA => UnseenReason.staleLocation,
    HiddenReason.BELUM_JAWAB_PINDAH => UnseenReason.unansweredMove,
    _ => null,
  };

  static EndReason _end(SessionEndReason r) => switch (r) {
    SessionEndReason.AUTO_TANPA_LOKASI => EndReason.noLocation,
    SessionEndReason.AUTO_JADWAL_SELESAI => EndReason.scheduleOver,
    SessionEndReason.AUTO_MANGKAL_MAKS => EndReason.mangkalMax,
    SessionEndReason.ADMIN_HENTIKAN => EndReason.admin,
    _ => EndReason.other,
  };

  static PlaceSuggestion? _suggestion(SpotSuggestion? s) => s == null
      ? null
      : PlaceSuggestion(
          name: s.name,
          lat: s.lat.toDouble(),
          lng: s.lng.toDouble(),
        );

  static SellingState _state(SellingStatus s) => switch (s) {
    SellingStatus.BERJUALAN => SellingState.selling,
    SellingStatus.ISTIRAHAT => SellingState.resting,
    _ => SellingState.offline,
  };

  @override
  Future<HomeSummary> home() => guardApi(() async {
    final h = (await _sesi.getSellerHome()).data!.data;
    final end = h.lastSessionEnd;
    return HomeSummary(
      state: _state(h.sellingStatus),
      session: h.session == null ? null : mapSession(h.session!),
      lastEnd: end == null
          ? null
          : SessionEnd(
              reason: _end(end.endReason),
              endedAt: end.endedAt,
              text: end.text,
              spotName: end.spotName,
              lastLocationAt: end.lastLocationAt,
            ),
      delivery: DeliveryInfo(
        enabled: h.delivery.enabled,
        fee: h.delivery.fee,
        radiusKm: h.delivery.radiusKm.toDouble(),
      ),
      products: CatalogSummary(
        available: h.productsSummary.available,
        unavailable: h.productsSummary.unavailable,
        hiddenByAdmin: h.productsSummary.hiddenByAdmin,
        withoutPhoto: h.productsSummary.withoutPhoto,
      ),
      spotsCount: h.spotsCount,
      lastMode: h.lastSellingMode == null
          ? null
          : (h.lastSellingMode == SellingMode.MANGKAL
                ? SaleMode.mangkal
                : SaleMode.keliling),
    );
  });

  @override
  Future<StartResult> start(GeoPosition pos, {String? deviceName}) =>
      guardApi(() async {
        final r = (await _sesi.startSellingSession(
          sessionStartBody: SessionStartBody(
            (b) => b
              ..lat = pos.lat
              ..lng = pos.lng
              ..accuracyM = pos.accuracyM
              ..deviceName = deviceName,
          ),
        )).data!.data;
        return StartResult(
          session: mapSession(r.session),
          askJualanDiSini:
              r.needsConfirmation == NeedsConfirmation.JUALAN_DI_SINI,
          suggestion: _suggestion(r.suggestion),
          alreadyRunning: r.alreadyRunning,
        );
      });

  @override
  Future<ModeResult> changeMode(
    SaleMode mode,
    GeoPosition pos, {
    int? spotId,
    NewPlace? newSpot,
  }) => guardApi(() async {
    final r = (await _sesi.changeSellingMode(
      sessionModeBody: SessionModeBody((b) {
        b
          ..mode = mode == SaleMode.mangkal
              ? SellingMode.MANGKAL
              : SellingMode.KELILING
          ..lat = pos.lat
          ..lng = pos.lng
          ..accuracyM = pos.accuracyM
          ..spotId = spotId;
        if (newSpot != null) {
          b.newSpot
            ..name = newSpot.name
            ..landmark = newSpot.landmark;
        }
      }),
    )).data!.data;
    return ModeResult(
      session: mapSession(r.session),
      askMangkalDiSini:
          r.needsConfirmation == NeedsConfirmation.MANGKAL_DI_SINI,
      suggestion: _suggestion(r.suggestion),
      spotCreated: r.spotCreated,
      spotReused: r.spotReused,
      autoRemovedName: r.spotAutoRemoved?.name,
    );
  });

  static LocationTrigger _trigger(LocTrigger t) => switch (t) {
    LocTrigger.periodic => LocationTrigger.GPS_BERKALA,
    LocTrigger.manual => LocationTrigger.MANUAL,
    LocTrigger.geofenceExit => LocationTrigger.GEOFENCE_KELUAR,
    LocTrigger.geofenceEnter => LocationTrigger.GEOFENCE_MASUK,
    LocTrigger.appOpened => LocationTrigger.APP_DIBUKA,
  };

  @override
  Future<LocationResult> reportLocation(
    GeoPosition pos,
    LocTrigger trigger, {
    DateTime? recordedAt,
  }) => guardApi(() async {
    final r = (await _sesi.reportSellerLocation(
      sessionLocationBody: SessionLocationBody(
        (b) => b
          ..lat = pos.lat
          ..lng = pos.lng
          ..accuracyM = pos.accuracyM
          ..recordedAt = (recordedAt ?? DateTime.now()).toUtc()
          ..trigger = _trigger(trigger),
      ),
    )).data!.data;
    return LocationResult(
      accepted: r.accepted,
      visibleToBuyers: r.visibleToBuyers,
      hiddenReason: _hidden(r.hiddenReason),
      pendingMoveQuestion: r.pendingQuestion == PendingQuestion.PINDAH_TEMPAT,
      autoEndAt: r.autoEndAt,
    );
  });

  @override
  Future<ActiveSession?> answerMove(MoveChoice answer, GeoPosition? pos) =>
      guardApi(() async {
        final r = (await _sesi.answerMovedQuestion(
          moveAnswerBody: MoveAnswerBody(
            (b) => b
              ..answer = switch (answer) {
                MoveChoice.mangkalHere => MoveAnswer.MANGKAL_DI_SINI,
                MoveChoice.keliling => MoveAnswer.KELILING,
                MoveChoice.stop => MoveAnswer.BERHENTI,
              }
              ..lat = pos?.lat
              ..lng = pos?.lng
              ..accuracyM = pos?.accuracyM,
          ),
        )).data!.data;
        return r.session == null ? null : mapSession(r.session!);
      });

  @override
  Future<ActiveSession> pause() => guardApi(
    () async =>
        mapSession((await _sesi.breakSellingSession()).data!.data.session),
  );

  OptionalPositionBody? _pos(GeoPosition? p) => p == null
      ? null
      : OptionalPositionBody(
          (b) => b
            ..lat = p.lat
            ..lng = p.lng
            ..accuracyM = p.accuracyM,
        );

  @override
  Future<ActiveSession> resume({GeoPosition? pos}) => guardApi(
    () async => mapSession(
      (await _sesi.resumeSellingSession(optionalPositionBody: _pos(pos)))
          .data!
          .data
          .session,
    ),
  );

  @override
  Future<void> stop({GeoPosition? pos}) =>
      guardApi(() => _sesi.stopSellingSession(optionalPositionBody: _pos(pos)));

  @override
  Future<ActiveSession> setDeliveryNow({required bool available}) => guardApi(
    () async => mapSession(
      (await _sesi.setDeliveryAvailableNow(
        deliveryNowBody: DeliveryNowBody((b) => b.available = available),
      )).data!.data.session,
    ),
  );
}

/// Sesi palsu di memori (aturan AT2-30..55 secara ringkas, tanpa server).
class FakeSessionRepository implements SessionRepository {
  FakeSessionRepository(this._s) : _spots = FakeSpotRepository(_s);

  final FakeLapakStore _s;
  final FakeSpotRepository _spots;

  static const autoEnd = Duration(minutes: 60);
  static const mangkalMax = Duration(hours: 12);

  ActiveSession _require() {
    final s = _s.session;
    if (s == null) {
      throw const KlApiException(
        kind: KlErrorKind.conflict,
        message: 'Sesi jualan tidak aktif.',
        statusCode: 409,
        code: 'SESI_TIDAK_AKTIF',
      );
    }
    return s;
  }

  void _markCurrent(int? spotId) {
    for (var i = 0; i < _s.spots.length; i++) {
      final sp = _s.spots[i];
      final cur = sp.id == spotId;
      if (sp.isCurrent != cur) {
        _s.spots[i] = sp.copyWith(
          isCurrent: cur,
          lastUsedAt: cur ? DateTime.now() : null,
        );
      }
    }
  }

  /// Jam akhir jadwal tempat yang mencakup sekarang ("21.00"), bila ada.
  String? _scheduleEnd(int spotId) {
    final spot = _s.spots.where((x) => x.id == spotId).firstOrNull;
    if (spot == null) return null;
    final now = DateTime.now();
    final minutes = now.hour * 60 + now.minute;
    for (final r in spot.schedules) {
      final today = r.days.contains(now.weekday);
      final yesterday = r.days.contains(now.weekday == 1 ? 7 : now.weekday - 1);
      final inToday =
          today &&
          minutes >= r.start.minutes &&
          (r.crossesMidnight || minutes < r.end.minutes);
      final fromYesterday =
          yesterday && r.crossesMidnight && minutes < r.end.minutes;
      if (inToday || fromYesterday) return r.end.label;
    }
    return null;
  }

  ActiveSession _mangkalAt(ActiveSession base, int spotId) {
    final spot = _s.spots.firstWhere((x) => x.id == spotId);
    _markCurrent(spot.id);
    final end = _scheduleEnd(spot.id);
    return base.copyWith(
      mode: SaleMode.mangkal,
      spot: () => ActiveSpot(
        id: spot.id,
        name: spot.name,
        landmark: spot.landmark,
        lat: spot.lat,
        lng: spot.lng,
      ),
      position: GeoPosition(spot.lat, spot.lng),
      locationAt: DateTime.now(),
      autoEndAt: DateTime.now().add(end == null ? mangkalMax : autoEnd),
      scheduleEndLabel: () => end,
      visibleToBuyers: true,
      hiddenReason: () => null,
      hiddenText: () => null,
      pendingMoveQuestion: false,
    );
  }

  ActiveSession _keliling(ActiveSession base, GeoPosition pos) {
    _markCurrent(null);
    return base.copyWith(
      mode: SaleMode.keliling,
      spot: () => null,
      position: pos,
      locationAt: DateTime.now(),
      autoEndAt: DateTime.now().add(autoEnd),
      scheduleEndLabel: () => null,
      visibleToBuyers: true,
      hiddenReason: () => null,
      hiddenText: () => null,
      pendingMoveQuestion: false,
    );
  }

  @override
  Future<HomeSummary> home() async {
    await _s.delay();
    final session = _s.session;
    return HomeSummary(
      state: session?.state ?? SellingState.offline,
      session: session,
      lastEnd: session == null ? _s.lastEnd : null,
      delivery: _s.homeDelivery,
      products: _s.productsSummary,
      spotsCount: _s.spots.length,
      lastMode: _s.lastMode,
    );
  }

  @override
  Future<StartResult> start(GeoPosition pos, {String? deviceName}) async {
    await _s.delay();
    final running = _s.session;
    if (running != null) {
      return StartResult(session: running, alreadyRunning: true);
    }
    _s.lastEnd = null;
    final delivery = _s.settings.deliveryEnabled;
    final base = ActiveSession(
      id: _s.nextId(),
      startedAt: DateTime.now(),
      state: SellingState.selling,
      mode: SaleMode.keliling,
      position: pos,
      locationAt: DateTime.now(),
      deliveryNow: delivery,
      deliveryToggleVisible: delivery,
      autoEndAt: DateTime.now().add(autoEnd),
    );
    final mode = _s.lastMode ?? SaleMode.mangkal; // tipe KEDUANYA → Mangkal
    if (mode == SaleMode.mangkal) {
      final spot = _spots.nearest(pos.lat, pos.lng);
      if (spot != null) {
        final s = _mangkalAt(base, spot.id);
        _s.session = s;
        return StartResult(session: s);
      }
      // KPT-140: tetap mulai sebagai Keliling sementara.
      final s = _keliling(base, pos);
      _s.session = s;
      return StartResult(
        session: s,
        askJualanDiSini: true,
        suggestion: PlaceSuggestion(
          name: 'Dekat sini',
          lat: pos.lat,
          lng: pos.lng,
        ),
      );
    }
    final s = _keliling(base, pos);
    _s.session = s;
    return StartResult(session: s);
  }

  @override
  Future<ModeResult> changeMode(
    SaleMode mode,
    GeoPosition pos, {
    int? spotId,
    NewPlace? newSpot,
  }) async {
    await _s.delay();
    final cur = _require();
    if (cur.state == SellingState.resting) {
      throw const KlApiException(
        kind: KlErrorKind.conflict,
        message: 'Status tidak bisa diubah dari kondisi sekarang.',
        statusCode: 409,
        code: 'TRANSISI_TIDAK_SAH',
      );
    }
    if (mode == SaleMode.keliling) {
      final s = _keliling(cur, pos);
      _s.session = s;
      _s.lastMode = SaleMode.keliling;
      return ModeResult(session: s);
    }
    if (spotId != null) {
      final s = _mangkalAt(cur, spotId);
      _s.session = s;
      _s.lastMode = SaleMode.mangkal;
      return ModeResult(session: s);
    }
    if (newSpot != null) {
      final saved = _spots.createNow(
        lat: pos.lat,
        lng: pos.lng,
        name: newSpot.name,
        landmark: newSpot.landmark,
      );
      final s = _mangkalAt(cur, saved.spot.id);
      _s.session = s;
      _s.lastMode = SaleMode.mangkal;
      return ModeResult(
        session: s,
        spotCreated: !saved.reusedExisting,
        spotReused: saved.reusedExisting,
        autoRemovedName: saved.autoRemoved?.name,
      );
    }
    final near = _spots.nearest(pos.lat, pos.lng);
    if (near == null) {
      return ModeResult(
        session: cur,
        askMangkalDiSini: true,
        suggestion: PlaceSuggestion(
          name: 'Dekat sini',
          lat: pos.lat,
          lng: pos.lng,
        ),
      );
    }
    final s = _mangkalAt(cur, near.id);
    _s.session = s;
    _s.lastMode = SaleMode.mangkal;
    return ModeResult(session: s);
  }

  @override
  Future<LocationResult> reportLocation(
    GeoPosition pos,
    LocTrigger trigger, {
    DateTime? recordedAt,
  }) async {
    await _s.delay();
    var s = _require();
    if (s.mode == SaleMode.keliling) {
      s = s.copyWith(
        position: pos,
        locationAt: DateTime.now(),
        autoEndAt: DateTime.now().add(autoEnd),
        visibleToBuyers: true,
        hiddenReason: () => null,
        hiddenText: () => null,
      );
    } else if (s.spot != null) {
      final d = FakeSpotRepository.distanceM(
        pos.lat,
        pos.lng,
        s.spot!.lat,
        s.spot!.lng,
      );
      final acc = (pos.accuracyM ?? 0).toDouble();
      if (d > s.geofenceRadiusM + acc) {
        s = s.copyWith(pendingMoveQuestion: true);
      } else if (d <= s.geofenceRadiusM) {
        s = s.copyWith(
          pendingMoveQuestion: false,
          visibleToBuyers: true,
          hiddenReason: () => null,
          hiddenText: () => null,
        );
      }
    }
    _s.session = s;
    return LocationResult(
      accepted: true,
      visibleToBuyers: s.visibleToBuyers,
      hiddenReason: s.hiddenReason,
      pendingMoveQuestion: s.pendingMoveQuestion,
      autoEndAt: s.autoEndAt,
    );
  }

  @override
  Future<ActiveSession?> answerMove(MoveChoice answer, GeoPosition? pos) async {
    await _s.delay();
    final cur = _s.session;
    if (cur == null) return null;
    switch (answer) {
      case MoveChoice.stop:
        await stop(pos: pos);
        return null;
      case MoveChoice.keliling:
        final s = _keliling(cur, pos ?? cur.position);
        _s.session = s;
        _s.lastMode = SaleMode.keliling;
        return s;
      case MoveChoice.mangkalHere:
        final p = pos ?? cur.position;
        final saved = _spots.createNow(lat: p.lat, lng: p.lng);
        final s = _mangkalAt(cur, saved.spot.id);
        _s.session = s;
        _s.lastMode = SaleMode.mangkal;
        return s;
    }
  }

  @override
  Future<ActiveSession> pause() async {
    await _s.delay();
    final s = _require().copyWith(state: SellingState.resting);
    _s.session = s;
    return s;
  }

  @override
  Future<ActiveSession> resume({GeoPosition? pos}) async {
    await _s.delay();
    var s = _require().copyWith(state: SellingState.selling);
    if (s.mode == SaleMode.keliling && pos != null) {
      s = s.copyWith(position: pos, locationAt: DateTime.now());
    }
    s = s.copyWith(autoEndAt: DateTime.now().add(autoEnd));
    _s.session = s;
    return s;
  }

  @override
  Future<void> stop({GeoPosition? pos}) async {
    await _s.delay();
    final s = _s.session;
    if (s != null) _s.lastMode = s.mode;
    _markCurrent(null);
    _s.session = null;
  }

  @override
  Future<ActiveSession> setDeliveryNow({required bool available}) async {
    await _s.delay();
    final cur = _require();
    if (!_s.settings.deliveryEnabled) {
      throw FakeLapakStore.invalid(
        'available',
        "Nyalakan dulu 'Saya bisa mengantar' di Pengaturan Lapak.",
      );
    }
    final s = cur.copyWith(deliveryNow: available);
    _s.session = s;
    return s;
  }
}
