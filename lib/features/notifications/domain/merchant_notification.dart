/// Satu baris kotak Notifikasi H10 (E13). `kind` tetap teks agar jenis baru
/// dari server tidak membuat app gagal.
class MerchantNotification {
  const MerchantNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.screen,
    required this.createdAt,
    this.targetId,
    this.readAt,
  });

  final String id;
  final String kind;
  final String title;
  final String body;

  /// `target.screen` dari server, mis. `DAGANGAN`, `TEMPAT`, `PENGATURAN_LAPAK`, `BERANDA`.
  final String screen;
  final String? targetId;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get unread => readAt == null;

  MerchantNotification markRead(DateTime at) => MerchantNotification(
    id: id,
    kind: kind,
    title: title,
    body: body,
    screen: screen,
    targetId: targetId,
    createdAt: createdAt,
    readAt: at,
  );
}

/// Jenis notifikasi PLAN-02 §8 yang dikenali app (selain itu ikon umum).
abstract final class NotificationKinds {
  static const productHidden = 'PRODUK_DISEMBUNYIKAN';
  static const updatedByAdmin = 'LAPAK_DIPERBARUI_ADMIN';
  static const sessionAutoEnded = 'SESI_DIAKHIRI_OTOMATIS';
  static const sessionStoppedByAdmin = 'SESI_DIHENTIKAN_ADMIN';

  /// Tidak pernah ditampilkan di kotak (KPT-170): hanya notifikasi beraksi.
  static const sessionEndingSoon = 'SESI_AKAN_BERAKHIR';
}
