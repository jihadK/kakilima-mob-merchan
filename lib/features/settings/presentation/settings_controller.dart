import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/load_state.dart';
import '../../home/domain/home_summary.dart';
import '../../home/presentation/home_controller.dart';
import '../data/settings_repository.dart';
import '../domain/stall_settings.dart';

class SettingsState {
  const SettingsState({
    this.load = const LoadState(),
    this.pending = const {},
    this.uploading = false,
  });

  final LoadState<StallSettings> load;

  /// Field E51 yang menunggu sinyal.
  final Set<String> pending;
  final bool uploading;

  StallSettings? get settings => load.data;

  SettingsState copyWith({
    LoadState<StallSettings>? load,
    Set<String>? pending,
    bool? uploading,
  }) => SettingsState(
    load: load ?? this.load,
    pending: pending ?? this.pending,
    uploading: uploading ?? this.uploading,
  );
}

/// Hasil simpan satu field.
enum SaveOutcome { saved, queued, rejected }

class SettingsController extends Notifier<SettingsState> {
  late final RetryQueue<String, SettingsPatch> _queue;

  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  /// Pesan galat terakhir dari server (422).
  String? lastError;

  /// Mematikan antar saat berjualan juga mematikan "Bisa antar sekarang".
  bool lastTurnedOffDeliveryNow = false;

  @override
  SettingsState build() {
    _queue = RetryQueue<String, SettingsPatch>(
      send: (_, p) async => _apply(await _repo.patch(p)),
      onSent: (k) => _pending(k, false),
      onRejected: (k, _) {
        _pending(k, false);
        load();
      },
    );
    ref.onDispose(_queue.dispose);
    Future.microtask(load);
    return const SettingsState(load: LoadState(loading: true));
  }

  Future<void> load() async {
    state = state.copyWith(
      load: state.load.copyWith(loading: true, error: state.load.error),
    );
    try {
      final s = await _repo.get();
      if (ref.mounted) state = state.copyWith(load: LoadState(data: s));
    } on KlApiException catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          load: state.load.copyWith(loading: false, error: e),
        );
      }
    }
  }

  void _pending(String k, bool on) {
    if (!ref.mounted) return;
    final next = {...state.pending};
    on ? next.add(k) : next.remove(k);
    state = state.copyWith(pending: next);
  }

  void _apply(StallSettings s) {
    if (!ref.mounted) return;
    state = state.copyWith(load: LoadState(data: s));
    ref
        .read(homeControllerProvider.notifier)
        .deliveryChanged(
          DeliveryInfo(
            enabled: s.deliveryEnabled,
            fee: s.deliveryFee,
            radiusKm: s.effectiveRadiusKm,
          ),
          deliveryNowOff: !s.deliveryEnabled,
        );
  }

  /// E51 PATCH satu field, tampil seketika.
  Future<SaveOutcome> patch(SettingsPatch p) async {
    final before = state.settings;
    if (before == null) return SaveOutcome.rejected;
    final selling = ref.read(homeControllerProvider).session != null;
    lastTurnedOffDeliveryNow =
        p.deliveryEnabled == false &&
        selling &&
        (ref.read(homeControllerProvider).session?.deliveryNow ?? false);
    state = state.copyWith(load: LoadState(data: before.apply(p)));
    try {
      _apply(await _repo.patch(p));
      return SaveOutcome.saved;
    } on KlApiException catch (e) {
      if (e.isOffline) {
        _queue.enqueue(p.field, p);
        _pending(p.field, true);
        return SaveOutcome.queued;
      }
      lastError = e.firstFieldError(p.field) ?? e.message;
      state = state.copyWith(load: LoadState(data: before));
      return SaveOutcome.rejected;
    }
  }

  /// E51b foto lapak (hanya Ganti, lapak tidak bisa tanpa foto — KPT-158).
  Future<KlApiException?> replacePhoto(String path) async {
    state = state.copyWith(uploading: true);
    try {
      final s = await _repo.replaceStallPhoto(path);
      if (ref.mounted) state = state.copyWith(load: LoadState(data: s));
      return null;
    } on KlApiException catch (e) {
      return e;
    } finally {
      if (ref.mounted) state = state.copyWith(uploading: false);
    }
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);
