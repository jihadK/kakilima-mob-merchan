import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../home/domain/home_summary.dart';
import '../../home/presentation/home_controller.dart';
import '../../home/presentation/session_actions.dart';
import '../data/session_tracker.dart';

/// Menangani kejadian dari notifikasi (H21 Berhenti → dialog KPT-162, H18
/// jawaban pindah, "Masih berjualan?") dan pertanyaan pindah yang tertunda
/// saat app dibuka (BR-LOK-10).
class SessionEventsListener extends ConsumerStatefulWidget {
  const SessionEventsListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SessionEventsListener> createState() =>
      _SessionEventsListenerState();
}

class _SessionEventsListenerState extends ConsumerState<SessionEventsListener> {
  StreamSubscription<TrackerEvent>? _sub;
  late final AppLifecycleListener _life;
  int? _moveAskedForSession;
  bool _dialogOpen = false;

  SessionActions get _actions => SessionActions(context, ref);

  @override
  void initState() {
    super.initState();
    _sub = ref.read(sessionTrackerProvider).events.listen(_onEvent);
    _life = AppLifecycleListener(onResume: _checkLaunchStop);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkLaunchStop());
  }

  @override
  void dispose() {
    _sub?.cancel();
    _life.dispose();
    super.dispose();
  }

  Future<void> _once(Future<void> Function() show) async {
    if (_dialogOpen || !mounted) return;
    _dialogOpen = true;
    try {
      await show();
    } finally {
      _dialogOpen = false;
    }
  }

  Future<void> _checkLaunchStop() async {
    if (!await ref.read(sessionTrackerProvider).takeLaunchStopRequest()) {
      return;
    }
    await _confirmStop();
  }

  Future<void> _confirmStop() async {
    if (!mounted) return;
    context.go(AppRoutes.home);
    // Tunggu sesi termuat sebelum bertanya.
    if (ref.read(homeControllerProvider).home == null) {
      await ref.read(homeControllerProvider.notifier).load();
    }
    if (!mounted) return;
    await _once(_actions.confirmStopFromNotification);
  }

  Future<void> _onEvent(TrackerEvent e) async {
    if (!mounted) return;
    switch (e) {
      case StopRequested():
        await _confirmStop();
      case MoveAnswered(:final choice):
        await _actions.answerMove(choice);
      case StillSellingAnswered(:final stillSelling):
        final s = ref.read(homeControllerProvider).session;
        if (s == null) return;
        if (!stillSelling) {
          await _actions.stop();
        } else if (s.mode == SaleMode.keliling) {
          await _actions.hereNow();
        } else {
          await _actions.resume();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(homeControllerProvider.select((s) => s.session), (_, s) {
      if (s == null || !s.pendingMoveQuestion || s.spot == null) return;
      if (_moveAskedForSession == s.id) return;
      _moveAskedForSession = s.id;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _once(_actions.askMove),
      );
    });
    return widget.child;
  }
}
