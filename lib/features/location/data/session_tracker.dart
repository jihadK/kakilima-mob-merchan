import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/dev_flags.dart';
import '../../home/domain/home_summary.dart';
import 'proto_tracker.dart';

/// Kejadian dari luar layar (notifikasi H21/H18) yang perlu ditangani app.
sealed class TrackerEvent {
  const TrackerEvent();
}

/// [Berhenti] di notifikasi permanen Keliling → app terbuka + dialog
/// "Berhenti jualan?" (KPT-162).
class StopRequested extends TrackerEvent {
  const StopRequested();
}

/// Jawaban "Anda pindah tempat?" dari notifikasi heads-up saat app terbuka.
class MoveAnswered extends TrackerEvent {
  const MoveAnswered(this.choice);

  final MoveChoice choice;
}

/// Jawaban "Masih berjualan?" (KPT-143).
class StillSellingAnswered extends TrackerEvent {
  const StillSellingAnswered({required this.stillSelling});

  final bool stillSelling;
}

/// Penjaga lokasi latar selama sesi: layanan latar + notifikasi permanen saat
/// **Keliling**, geofence saat **Mangkal** (PLAN-02 §0.4). Hanya app Pedagang.
abstract interface class SessionTracker {
  Stream<TrackerEvent> get events;

  /// Samakan layanan latar dengan sesi (null = tidak berjualan → semua mati).
  Future<void> sync(ActiveSession? session);

  /// App dibuka dari tombol [Berhenti] saat app tertutup → dialog konfirmasi.
  Future<bool> takeLaunchStopRequest();

  /// Status untuk layar log purwarupa.
  Future<({bool keliling, bool geofence})> status();

  /// Uji tampilan notifikasi di HP (purwarupa).
  Future<void> testMoveQuestion(String spotName);
  Future<void> testStillSelling({required bool keliling, String? spotName});
}

/// Bawaan: belum ada lokasi latar sampai token pedagang tersedia (KPT-119);
/// sesi tetap berjalan selama app terbuka.
class NoopSessionTracker implements SessionTracker {
  const NoopSessionTracker();

  @override
  Stream<TrackerEvent> get events => const Stream.empty();

  @override
  Future<void> sync(ActiveSession? session) async {}

  @override
  Future<bool> takeLaunchStopRequest() async => false;

  @override
  Future<({bool keliling, bool geofence})> status() async =>
      (keliling: false, geofence: false);

  @override
  Future<void> testMoveQuestion(String spotName) async {}

  @override
  Future<void> testStillSelling({
    required bool keliling,
    String? spotName,
  }) async {}
}

final sessionTrackerProvider = Provider<SessionTracker>((ref) {
  if (!ref.watch(merchantDevFlagsProvider).locationProto) {
    return const NoopSessionTracker();
  }
  final t = ProtoSessionTracker();
  ref.onDispose(t.dispose);
  return t;
});
