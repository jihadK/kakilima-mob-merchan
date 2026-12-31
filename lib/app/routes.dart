/// Nama rute terpusat agar navigasi tidak memakai string lepas.
abstract final class AppRoutes {
  /// H01 Pembuka.
  static const splash = '/';

  /// H02 Masuk & H03 Kode (UI saja). App Pedagang selalu wajib masuk.
  static const login = '/masuk';
  static const loginCode = '/masuk/kode';

  /// H13 Perlu pembaruan.
  static const update = '/perbarui';
}

/// Tautan cadangan Play Store bila E10 belum pernah terbaca.
const merchantPlayStoreUrl =
    'https://play.google.com/store/apps/details?id=id.kakilima.merchant';
