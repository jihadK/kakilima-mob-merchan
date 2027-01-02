/// Nama rute terpusat agar navigasi tidak memakai string lepas.
abstract final class AppRoutes {
  /// H01 Pembuka.
  static const splash = '/';

  /// H02 Masuk & H03 Kode (UI saja). App Pedagang selalu wajib masuk.
  static const login = '/masuk';
  static const loginCode = '/masuk/kode';

  /// H13 Perlu pembaruan.
  static const update = '/perbarui';

  // Menu bawah PLAN-02: Beranda · Dagangan · Notifikasi · Akun.
  /// H07 Beranda.
  static const home = '/beranda';

  /// H22 Dagangan.
  static const catalog = '/dagangan';

  /// H23 Tambah dagangan.
  static const productNew = '/dagangan/baru';

  /// H23 Ubah dagangan (`/dagangan/<id>`).
  static String productEdit(int id) => '/dagangan/$id';

  /// H10 Notifikasi.
  static const notifications = '/notifikasi';

  /// H11 Akun.
  static const account = '/akun';

  /// H24 Pengaturan Lapak.
  static const settings = '/akun/pengaturan-lapak';

  /// H25 Tempat mangkal saya.
  static const spots = '/akun/tempat';

  /// H26 Ubah tempat & jadwal (`/akun/tempat/<id>`).
  static String spotEdit(int id) => '/akun/tempat/$id';

  /// Log purwarupa lokasi (dev, `KL_LOKASI_PROTO`).
  static const protoLog = '/akun/purwarupa-lokasi';

  /// H19 Izin lokasi (dibuka di atas menu bawah; hasil `bool` lewat pop).
  static const permission = '/izin-lokasi';

  /// H20 Lokasi latar (prominent disclosure).
  static const backgroundPermission = '/izin-lokasi-latar';
}

/// Tautan cadangan Play Store bila E10 belum pernah terbaca.
const merchantPlayStoreUrl =
    'https://play.google.com/store/apps/details?id=id.kakilima.merchant';
