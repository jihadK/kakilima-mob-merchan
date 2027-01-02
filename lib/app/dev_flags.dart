import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

/// Penanda khusus build **dev** (diabaikan di prod).
///
/// - `KL_DEMO=true` → app memakai **data palsu di lapisan repository**
///   (KPT-150) dan membuka Beranda tanpa masuk, karena token pedagang belum
///   ada (KPT-119). Tidak ada request ke `/seller/*`, tidak ada jalan pintas
///   login di server.
/// - `KL_LOKASI_PROTO=true` → purwarupa lokasi latar (PLAN-02 §0.4): layanan
///   latar Keliling, geofence Mangkal, notifikasi beraksi; semua hanya dicatat
///   ke log lokal di HP, tanpa server.
class MerchantDevFlags {
  const MerchantDevFlags({required this.demo, required this.locationProto});

  factory MerchantDevFlags.fromEnvironment(KlEnv env) {
    const demo = bool.fromEnvironment('KL_DEMO');
    const proto = bool.fromEnvironment('KL_LOKASI_PROTO');
    return MerchantDevFlags(
      demo: env.isDev && demo,
      locationProto: env.isDev && proto,
    );
  }

  final bool demo;
  final bool locationProto;
}

final merchantDevFlagsProvider = Provider<MerchantDevFlags>(
  (ref) => MerchantDevFlags.fromEnvironment(ref.watch(klEnvProvider)),
);
