import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/data_source.dart';
import '../../../common/fake/fake_lapak_store.dart';
import '../domain/merchant_profile.dart';

/// Profil pedagang (E04 `/me`).
abstract interface class ProfileRepository {
  Future<MerchantProfile> me();
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ref.watch(useFakeSellerDataProvider)
      ? FakeProfileRepository(ref.watch(fakeLapakStoreProvider))
      : ApiProfileRepository(ref.watch(klApiProvider)),
);

/// Profil untuk hero Beranda, Akun, dan pesan WhatsApp Admin.
final merchantProfileProvider = FutureProvider<MerchantProfile>(
  (ref) => ref.watch(profileRepositoryProvider).me(),
  retry: (_, _) => null,
);

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._api);

  final KakilimaApi _api;

  static String phoneLabel(String e164) {
    var d = e164.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('62')) d = '0${d.substring(2)}';
    if (d.length < 8) return d;
    return '${d.substring(0, 4)}-${d.substring(4, 8)}-${d.substring(8)}';
  }

  @override
  Future<MerchantProfile> me() => guardApi(() async {
    final me = (await _api.getProfilApi().getMe()).data!.data;
    final s = me.seller;
    return MerchantProfile(
      name: me.name ?? '',
      phoneLabel: phoneLabel(me.phone),
      businessName: s?.businessName ?? '',
      categoryName: s?.category.name ?? '',
      sellerTypeLabel: s?.sellerTypeLabel ?? '',
      verified: s?.verificationStatus == VerificationStatus.TERVERIFIKASI,
      verificationLabel: s?.verificationLabel,
    );
  });
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this._s);

  final FakeLapakStore _s;

  @override
  Future<MerchantProfile> me() async {
    await _s.delay();
    return _s.profile;
  }
}
