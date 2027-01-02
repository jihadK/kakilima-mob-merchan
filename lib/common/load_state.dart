import 'dart:async';

import 'package:kakilima_core/kakilima_core.dart';

/// Keadaan layar berbasis data: data terakhir tetap disimpan saat memuat ulang
/// atau gagal (offline ramah, SPEC-PLAN-02 Pola bersama "Offline").
class LoadState<T> {
  const LoadState({this.data, this.loading = false, this.error});

  final T? data;
  final bool loading;
  final KlApiException? error;

  bool get isOffline => error?.isOffline ?? false;

  /// Belum pernah dimuat dan sedang memuat → kerangka.
  bool get firstLoad => data == null && loading;

  /// Belum pernah dimuat dan gagal → "Belum bisa dimuat / Coba Lagi".
  bool get firstError => data == null && !loading && error != null;

  LoadState<T> copyWith({T? data, bool? loading, KlApiException? error}) =>
      LoadState(
        data: data ?? this.data,
        loading: loading ?? this.loading,
        error: error,
      );
}

/// Pengulang otomatis untuk perubahan "simpan langsung" yang gagal karena
/// sinyal (NFR-04): nilai terakhir per kunci dikirim ulang tiap [interval].
class RetryQueue<K, V> {
  RetryQueue({
    required this.send,
    this.interval = const Duration(seconds: 10),
    this.onSent,
    this.onRejected,
  });

  final Future<void> Function(K key, V value) send;
  final Duration interval;

  /// Terkirim setelah antri.
  final void Function(K key)? onSent;

  /// Server menolak (4xx) — perubahan dibatalkan.
  final void Function(K key, KlApiException error)? onRejected;

  final _pending = <K, V>{};
  Timer? _timer;

  Set<K> get keys => _pending.keys.toSet();
  bool contains(K key) => _pending.containsKey(key);

  void enqueue(K key, V value) {
    _pending[key] = value;
    _timer ??= Timer.periodic(interval, (_) => flush());
  }

  void remove(K key) {
    _pending.remove(key);
    if (_pending.isEmpty) _stop();
  }

  Future<void> flush() async {
    for (final entry in _pending.entries.toList()) {
      try {
        await send(entry.key, entry.value);
        if (_pending[entry.key] == entry.value) _pending.remove(entry.key);
        onSent?.call(entry.key);
      } on KlApiException catch (e) {
        if (e.isOffline) return; // masih belum ada sinyal; coba lagi nanti
        _pending.remove(entry.key);
        onRejected?.call(entry.key, e);
      }
    }
    if (_pending.isEmpty) _stop();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() => _stop();
}
