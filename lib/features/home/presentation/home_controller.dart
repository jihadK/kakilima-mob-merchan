import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/load_state.dart';
import '../../catalog/domain/catalog_item.dart';
import '../../location/data/location_service.dart';
import '../../location/data/session_tracker.dart';
import '../data/session_repository.dart';
import '../domain/home_summary.dart';

/// Keadaan H07 (kartu sesi + baris Dagangan).
class HomeState {
  const HomeState({
    this.load = const LoadState(),
    this.starting = false,
    this.busy = false,
    this.problem,
    this.endedDismissed = false,
    this.queued = false,
  });

  final LoadState<HomeSummary> load;

  /// "Mencari lokasi Anda…" (maks. 15 dtk).
  final bool starting;

  /// Ganti mode / lapor lokasi sedang berjalan.
  final bool busy;

  /// H27 GPS mati / izin dicabut.
  final LocationProblem? problem;

  /// H28 sudah ditutup ×.
  final bool endedDismissed;

  /// Aksi sesi menunggu sinyal (ikon jam).
  final bool queued;

  HomeSummary? get home => load.data;
  ActiveSession? get session => load.data?.session;

  HomeState copyWith({
    LoadState<HomeSummary>? load,
    bool? starting,
    bool? busy,
    LocationProblem? Function()? problem,
    bool? endedDismissed,
    bool? queued,
  }) => HomeState(
    load: load ?? this.load,
    starting: starting ?? this.starting,
    busy: busy ?? this.busy,
    problem: problem == null ? this.problem : problem(),
    endedDismissed: endedDismissed ?? this.endedDismissed,
    queued: queued ?? this.queued,
  );
}

/// Hasil Mulai Jualan.
sealed class StartOutcome {
  const StartOutcome();
}

class StartGpsOff extends StartOutcome {
  const StartGpsOff();
}

class StartNoPosition extends StartOutcome {
  const StartNoPosition();
}

class StartFailed extends StartOutcome {
  const StartFailed(this.error);

  final KlApiException error;
}

class StartDone extends StartOutcome {
  const StartDone(this.result);

  final StartResult result;
}

/// Hasil ganti mode / jawab pindah.
sealed class ModeOutcome {
  const ModeOutcome();
}

class ModeNoPosition extends ModeOutcome {
  const ModeNoPosition();
}

class ModeFailed extends ModeOutcome {
  const ModeFailed(this.error);

  final KlApiException error;
}

class ModeDone extends ModeOutcome {
  const ModeDone(this.result);

  final ModeResult result;
}

enum _QueuedAction { pause, resume, stop, deliveryOn, deliveryOff }

class HomeController extends Notifier<HomeState> {
  GeoPosition? _lastPos;
  late final RetryQueue<String, _QueuedAction> _queue;

  /// H16 sudah ditanyakan di sesi ini (tidak muncul lagi, SPEC H16).
  int? askedJualanForSession;

  SessionRepository get _repo => ref.read(sessionRepositoryProvider);
  LocationService get _loc => ref.read(locationServiceProvider);
  SessionTracker get _tracker => ref.read(sessionTrackerProvider);

  GeoPosition? get lastPosition => _lastPos;

  @override
  HomeState build() {
    _queue = RetryQueue<String, _QueuedAction>(
      send: (_, a) => _send(a),
      onSent: (_) {
        if (ref.mounted) state = state.copyWith(queued: _queue.keys.isNotEmpty);
      },
      onRejected: (_, _) => load(),
    );
    ref.onDispose(_queue.dispose);
    Future.microtask(load);
    return const HomeState(load: LoadState(loading: true));
  }

  Future<void> load() async {
    state = state.copyWith(
      load: state.load.copyWith(loading: true, error: state.load.error),
    );
    try {
      final h = await _repo.home();
      if (!ref.mounted) return;
      state = state.copyWith(load: LoadState(data: h));
      unawaited(_tracker.sync(h.session));
      unawaited(checkLocationProblem());
    } on KlApiException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        load: state.load.copyWith(loading: false, error: e),
      );
    }
  }

  /// H27: periksa GPS & izin saat berjualan (dipanggil saat app kembali aktif).
  Future<void> checkLocationProblem() async {
    if (state.session == null) {
      if (state.problem != null) state = state.copyWith(problem: () => null);
      return;
    }
    LocationProblem? p;
    if (!await _loc.serviceEnabled()) {
      p = LocationProblem.gpsOff;
    } else if (await _loc.whenInUseStatus() != LocationAccess.granted) {
      p = LocationProblem.permissionRevoked;
    }
    if (ref.mounted && p != state.problem) {
      state = state.copyWith(problem: () => p);
    }
  }

  void _setSession(ActiveSession? s, {bool clearEnd = false}) {
    final h = state.home;
    if (h == null) return;
    state = state.copyWith(
      load: LoadState(
        data: h.copyWith(
          state: s?.state ?? SellingState.offline,
          session: () => s,
          lastEnd: clearEnd ? () => null : null,
        ),
      ),
    );
    unawaited(_tracker.sync(s));
  }

  Future<GeoPosition?> _position() async {
    final p = await _loc.current();
    if (p != null) _lastPos = p;
    return p ?? _lastPos;
  }

  /// Mulai Jualan (izin sudah dicek layar → H19).
  Future<StartOutcome> start() async {
    if (state.starting) return const StartNoPosition();
    state = state.copyWith(starting: true);
    try {
      if (!await _loc.serviceEnabled()) return const StartGpsOff();
      final pos = await _position();
      if (pos == null) return const StartNoPosition();
      final r = await _repo.start(pos);
      if (!ref.mounted) return StartDone(r);
      _setSession(r.session, clearEnd: true);
      state = state.copyWith(endedDismissed: false, problem: () => null);
      return StartDone(r);
    } on KlApiException catch (e) {
      return StartFailed(e);
    } finally {
      if (ref.mounted) state = state.copyWith(starting: false);
    }
  }

  /// Segmen Keliling | Mangkal, atau "Ya, mangkal di sini" (H16/H17) dengan
  /// [newSpot].
  Future<ModeOutcome> changeMode(SaleMode mode, {NewPlace? newSpot}) async {
    state = state.copyWith(busy: true);
    try {
      final pos = newSpot != null && _lastPos != null
          ? _lastPos
          : await _position();
      if (pos == null) return const ModeNoPosition();
      final r = await _repo.changeMode(mode, pos, newSpot: newSpot);
      if (ref.mounted) _setSession(r.session);
      return ModeDone(r);
    } on KlApiException catch (e) {
      return ModeFailed(e);
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }

  /// "Saya di sini sekarang" (E24 MANUAL).
  Future<KlApiException?> hereNow() async {
    state = state.copyWith(busy: true);
    try {
      final pos = await _position();
      if (pos == null) {
        return const KlApiException(
          kind: KlErrorKind.unknown,
          message: KlErrorMessages.unknown,
        );
      }
      final r = await _repo.reportLocation(pos, LocTrigger.manual);
      final s = state.session;
      if (ref.mounted && s != null) {
        _setSession(
          s.copyWith(
            position: pos,
            locationAt: DateTime.now(),
            visibleToBuyers: r.visibleToBuyers,
            hiddenReason: () => r.hiddenReason,
            hiddenText: () => r.visibleToBuyers ? null : s.hiddenText,
            pendingMoveQuestion: r.pendingMoveQuestion,
            autoEndAt: r.autoEndAt,
          ),
        );
      }
      return null;
    } on KlApiException catch (e) {
      return e;
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }

  /// H18 jawaban "Anda pindah tempat?" (E25). Null → sesi berakhir.
  Future<KlApiException?> answerMove(MoveChoice c) async {
    state = state.copyWith(busy: true);
    try {
      final pos = c == MoveChoice.stop ? _lastPos : await _position();
      final s = await _repo.answerMove(c, pos);
      if (ref.mounted) _setSession(s);
      return null;
    } on KlApiException catch (e) {
      return e;
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }

  // Istirahat / Lanjut / Berhenti / Bisa antar sekarang: tampil seketika,
  // diantri bila sinyal putus (SPEC H07 Keadaan tambahan).

  Future<void> _send(_QueuedAction a) async {
    switch (a) {
      case _QueuedAction.pause:
        final s = await _repo.pause();
        if (ref.mounted) _setSession(s);
      case _QueuedAction.resume:
        final s = await _repo.resume(pos: _lastPos);
        if (ref.mounted) _setSession(s);
      case _QueuedAction.stop:
        await _repo.stop(pos: _lastPos);
        if (ref.mounted) _setSession(null);
      case _QueuedAction.deliveryOn || _QueuedAction.deliveryOff:
        final s = await _repo.setDeliveryNow(
          available: a == _QueuedAction.deliveryOn,
        );
        if (ref.mounted) _setSession(s);
    }
  }

  /// true = terkirim, false = diantri.
  Future<bool> _optimistic(
    String key,
    _QueuedAction a,
    ActiveSession? optimistic,
  ) async {
    final before = state.session;
    _setSession(optimistic);
    try {
      await _send(a);
      return true;
    } on KlApiException catch (e) {
      if (!e.isOffline) {
        _setSession(before);
        rethrow;
      }
      _queue.enqueue(key, a);
      state = state.copyWith(queued: true);
      return false;
    }
  }

  Future<bool> pause() {
    final s = state.session!;
    return _optimistic(
      'state',
      _QueuedAction.pause,
      s.copyWith(state: SellingState.resting, deliveryNow: false),
    );
  }

  Future<bool> resume() {
    final s = state.session!;
    return _optimistic(
      'state',
      _QueuedAction.resume,
      s.copyWith(state: SellingState.selling),
    );
  }

  Future<bool> stop() {
    _queue.remove('delivery');
    return _optimistic('state', _QueuedAction.stop, null);
  }

  Future<bool> setDeliveryNow(bool on) {
    final s = state.session!;
    return _optimistic(
      'delivery',
      on ? _QueuedAction.deliveryOn : _QueuedAction.deliveryOff,
      s.copyWith(deliveryNow: on),
    );
  }

  void dismissEnded() => state = state.copyWith(endedDismissed: true);

  /// Ringkasan baris Dagangan mengikuti H22 tanpa memuat ulang E21.
  void catalogChanged(Catalog c) {
    final h = state.home;
    if (h == null) return;
    state = state.copyWith(
      load: LoadState(
        data: h.copyWith(
          products: CatalogSummary(
            available: c.available,
            unavailable: c.unavailable,
            hiddenByAdmin: c.hiddenByAdmin,
            withoutPhoto: c.withoutPhoto,
          ),
        ),
      ),
    );
  }

  /// Pengaturan antar berubah di H24.
  void deliveryChanged(DeliveryInfo d, {bool deliveryNowOff = false}) {
    final h = state.home;
    if (h == null) return;
    final s = h.session;
    state = state.copyWith(
      load: LoadState(
        data: h.copyWith(
          delivery: d,
          session: s == null
              ? null
              : () => s.copyWith(
                  deliveryToggleVisible: d.enabled,
                  deliveryNow: deliveryNowOff || !d.enabled
                      ? false
                      : s.deliveryNow,
                ),
        ),
      ),
    );
  }

  void spotsCountChanged(int n) {
    final h = state.home;
    if (h == null) return;
    state = state.copyWith(
      load: LoadState(data: h.copyWith(spotsCount: n)),
    );
  }
}

final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);
