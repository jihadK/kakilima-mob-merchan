import 'package:dio/dio.dart' show MultipartFile, DioMediaType;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../app/dev_flags.dart';
import 'fake/fake_lapak_store.dart';

/// Sumber data lapak: palsu (sebelum token pedagang ada, KPT-150) atau API
/// asli hasil generate. Layar tidak pernah tahu bedanya.
final useFakeSellerDataProvider = Provider<bool>(
  (ref) => ref.watch(merchantDevFlagsProvider).demo,
);

/// Satu penyimpanan palsu bersama untuk semua repository palsu.
final fakeLapakStoreProvider = Provider<FakeLapakStore>(
  (ref) => FakeLapakStore(),
);

/// Jalankan panggilan API; semua kegagalan menjadi [KlApiException].
Future<T> guardApi<T>(Future<T> Function() call) async {
  try {
    return await call();
  } catch (e) {
    throw KlApiException.from(e);
  }
}

/// Berkas foto (sudah dikompres di HP) untuk multipart `photos[]` / `photo`.
Future<MultipartFile> photoPart(String path) {
  final lower = path.toLowerCase();
  final subtype = lower.endsWith('.png')
      ? 'png'
      : lower.endsWith('.webp')
      ? 'webp'
      : 'jpeg';
  return MultipartFile.fromFile(
    path,
    contentType: DioMediaType('image', subtype),
  );
}
