import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/data_source.dart';
import '../../../common/fake/fake_lapak_store.dart';
import '../domain/stall_settings.dart';

/// Pengaturan Lapak (E51 GET/PATCH, E51b foto lapak).
abstract interface class SettingsRepository {
  Future<StallSettings> get();
  Future<StallSettings> patch(SettingsPatch p);
  Future<StallSettings> replaceStallPhoto(String path);
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => ref.watch(useFakeSellerDataProvider)
      ? FakeSettingsRepository(ref.watch(fakeLapakStoreProvider))
      : ApiSettingsRepository(ref.watch(klApiProvider)),
);

class ApiSettingsRepository implements SettingsRepository {
  ApiSettingsRepository(this._api);

  final KakilimaApi _api;

  LapakApi get _lapak => _api.getLapakApi();

  static StallSettings map(SellerSettings s) => StallSettings(
    businessName: s.businessName,
    categoryName: s.category.name,
    sellerTypeLabel: s.sellerTypeLabel,
    deliveryEnabled: s.deliveryEnabled,
    deliveryFee: s.deliveryFee,
    deliveryRadiusKm: s.deliveryRadiusKm?.toDouble(),
    deliveryRadiusDefaultKm: s.deliveryRadiusDefaultKm.toDouble(),
    showContact: s.showContact,
    stallPhotoUrl: s.stallPhotoUrl,
    updatedByAdmin: s.updatedByAdmin,
    timezoneLabel: klWireName(s.timezoneLabel),
  );

  @override
  Future<StallSettings> get() => guardApi(() async {
    return map((await _lapak.getSellerSettings()).data!.data);
  });

  @override
  Future<StallSettings> patch(SettingsPatch p) => guardApi(() async {
    final body = SellerSettingsPatch((b) {
      if (p.deliveryEnabled != null) b.deliveryEnabled = p.deliveryEnabled;
      if (p.deliveryFee != null) b.deliveryFee = p.deliveryFee;
      if (p.setRadius) b.deliveryRadiusKm = p.deliveryRadiusKm;
      if (p.showContact != null) b.showContact = p.showContact;
    });
    final r = await _lapak.updateSellerSettings(sellerSettingsPatch: body);
    return map(r.data!.data);
  });

  @override
  Future<StallSettings> replaceStallPhoto(String path) => guardApi(() async {
    final r = await _lapak.replaceStallPhoto(photo: await photoPart(path));
    return map(r.data!.data);
  });
}

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository(this._s);

  final FakeLapakStore _s;

  @override
  Future<StallSettings> get() async {
    await _s.delay();
    return _s.settings;
  }

  @override
  Future<StallSettings> patch(SettingsPatch p) async {
    await _s.delay();
    final fee = p.deliveryFee;
    if (fee != null && (fee < 0 || fee > SettingsRules.feeMax)) {
      throw FakeLapakStore.invalid('delivery_fee', 'Ongkir Rp0–Rp50.000.');
    }
    final km = p.deliveryRadiusKm;
    if (p.setRadius &&
        km != null &&
        (km < SettingsRules.radiusMin ||
            km > SettingsRules.radiusMax ||
            (km * 2) % 1 != 0)) {
      throw FakeLapakStore.invalid(
        'delivery_radius_km',
        'Radius 0,5–10 km, kelipatan 0,5.',
      );
    }
    _s.settings = _s.settings.apply(p);
    // AT2-20: mematikan antar saat jualan ikut mematikan "Bisa antar sekarang".
    final session = _s.session;
    if (p.deliveryEnabled != null && session != null) {
      _s.session = session.copyWith(
        deliveryNow: p.deliveryEnabled,
        deliveryToggleVisible: p.deliveryEnabled,
      );
    }
    return _s.settings;
  }

  @override
  Future<StallSettings> replaceStallPhoto(String path) async {
    await _s.delay();
    _s.settings = _s.settings.withPhoto(path);
    return _s.settings;
  }
}
