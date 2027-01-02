import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Log lokal purwarupa lokasi (PLAN-02 §0.4): hanya di HP ini, tidak pernah
/// dikirim ke server. Dipakai dari isolate utama, layanan latar, dan callback
/// geofence. Tidak memuat token / nomor HP.
abstract final class ProtoLog {
  static const fileName = 'kl_lokasi_proto.log';
  static const maxLines = 400;

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$fileName');
  }

  /// Koordinat dibulatkan 5 desimal (±1 m) — cukup untuk uji.
  static String coord(double lat, double lng) =>
      '${lat.toStringAsFixed(5)},${lng.toStringAsFixed(5)}';

  static Future<void> add(String source, String message) async {
    try {
      final f = await _file();
      final now = DateTime.now();
      final t =
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')} '
          '${now.hour.toString().padLeft(2, '0')}:'
          '${now.minute.toString().padLeft(2, '0')}:'
          '${now.second.toString().padLeft(2, '0')}';
      await f.writeAsString(
        '$t [$source] $message\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (_) {
      // Log purwarupa tidak boleh mengganggu sesi.
    }
  }

  /// Baris terbaru lebih dulu.
  static Future<List<String>> read() async {
    try {
      final f = await _file();
      if (!await f.exists()) return const [];
      final lines = (await f.readAsLines()).where((l) => l.isNotEmpty).toList();
      if (lines.length > maxLines) {
        final keep = lines.sublist(lines.length - maxLines);
        await f.writeAsString('${keep.join('\n')}\n', flush: true);
        return keep.reversed.toList();
      }
      return lines.reversed.toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> clear() async {
    try {
      final f = await _file();
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}
