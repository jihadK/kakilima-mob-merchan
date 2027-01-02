import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/load_state.dart';
import '../../home/presentation/home_controller.dart';
import '../data/spot_repository.dart';
import '../domain/stall_spot.dart';

/// H25/H26: tempat mangkal milik sendiri (E46–E50).
class SpotsController extends Notifier<LoadState<StallSpotList>> {
  SpotRepository get _repo => ref.read(spotRepositoryProvider);

  @override
  LoadState<StallSpotList> build() {
    Future.microtask(load);
    return const LoadState(loading: true);
  }

  Future<void> load() async {
    state = state.copyWith(loading: true, error: state.error);
    try {
      final l = await _repo.list();
      if (!ref.mounted) return;
      state = LoadState(data: l);
      ref
          .read(homeControllerProvider.notifier)
          .spotsCountChanged(l.items.length);
    } on KlApiException catch (e) {
      if (ref.mounted) state = state.copyWith(loading: false, error: e);
    }
  }

  StallSpot? byId(int id) {
    for (final s in state.data?.items ?? const <StallSpot>[]) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// E47 dari lokasi sekarang (AT2-10c). Daftar dimuat ulang sesudahnya
  /// (tempat lama bisa terhapus otomatis).
  Future<StallSpotSaved> create({
    required double lat,
    required double lng,
    String? name,
    String? address,
    String? landmark,
    String? photoPath,
  }) async {
    final saved = await _repo.create(
      lat: lat,
      lng: lng,
      name: name,
      address: address,
      landmark: landmark,
      photoPath: photoPath,
    );
    await load();
    return saved;
  }

  Future<StallSpot> update(StallSpot spot, SpotUpdate u) async {
    final saved = await _repo.update(spot.id, u, updatedAt: spot.updatedAt);
    await load();
    return saved;
  }

  Future<ScheduleSaveResult> replaceSchedules(
    StallSpot spot,
    List<ScheduleRow> rows,
  ) async {
    final r = await _repo.replaceSchedules(
      spot.id,
      rows,
      updatedAt: spot.updatedAt,
    );
    await load();
    return r;
  }

  Future<void> delete(StallSpot spot) async {
    await _repo.delete(spot.id);
    await load();
  }
}

final spotsControllerProvider =
    NotifierProvider<SpotsController, LoadState<StallSpotList>>(
      SpotsController.new,
    );
