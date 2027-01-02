import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' show Geolocator;
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../location/data/location_service.dart';
import '../../spots/data/spot_repository.dart';
import '../../spots/domain/stall_spot.dart';
import '../domain/home_summary.dart';
import 'home_controller.dart';
import 'session_sheets.dart';

/// Kunci: layar H20 sudah pernah ditampilkan (muncul sekali, SPEC H20).
const backgroundDisclosureShownKey = 'kl_h20_shown';

/// Aksi kartu sesi H07 yang butuh layar/lembar/toast. Dipakai H07 dan
/// pendengar notifikasi (H18/H21).
class SessionActions {
  SessionActions(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  HomeController get _c => ref.read(homeControllerProvider.notifier);
  LocationService get _loc => ref.read(locationServiceProvider);
  AppLocalizations get _l10n => AppLocalizations.of(context);

  void _toast(String text, {IconData? icon}) {
    if (context.mounted) showKlToast(context, text, icon: icon);
  }

  String _errorText(KlApiException e) =>
      e.isOffline ? _l10n.startNeedsInternet : e.message;

  /// H19 bila izin belum ada. true = boleh lanjut.
  Future<bool> ensureWhenInUse() async {
    if (await _loc.whenInUseStatus() == LocationAccess.granted) return true;
    if (!context.mounted) return false;
    final ok = await context.push<bool>(AppRoutes.permission);
    return ok ?? false;
  }

  /// H20 sekali saat pertama Mangkal (prominent disclosure, D2-06).
  Future<void> ensureBackgroundOnce() async {
    if (await _loc.backgroundGranted()) return;
    final prefs = ref.read(klPrefsProvider);
    if (prefs.getBool(backgroundDisclosureShownKey) ?? false) return;
    await prefs.setBool(backgroundDisclosureShownKey, true);
    if (!context.mounted) return;
    await context.push<bool>(AppRoutes.backgroundPermission);
  }

  Future<void> _gpsOff() async {
    final go = await showKlConfirmDialog(
      context,
      title: _l10n.gpsOffTitle,
      body: _l10n.gpsOffBody,
      confirmLabel: _l10n.locGpsOn,
      confirmIcon: Icons.gps_fixed_rounded,
      tone: KlConfirmTone.primary,
    );
    if (go) await _loc.openLocationSettings();
  }

  Future<String?> _address(String? fallback) async {
    final p = _c.lastPosition;
    if (p == null) return fallback;
    return await _loc.addressOf(p) ?? fallback;
  }

  /// Mulai Jualan: izin → posisi → E22.
  Future<void> start() async {
    if (!await ensureWhenInUse()) return;
    final outcome = await _c.start();
    if (!context.mounted) return;
    switch (outcome) {
      case StartGpsOff():
        await _gpsOff();
      case StartNoPosition():
        _toast(_l10n.positionUnavailable);
      case StartFailed(:final error):
        _toast(_errorText(error));
      case StartDone(:final result):
        final s = result.session;
        if (result.alreadyRunning) return;
        if (result.askJualanDiSini && _c.askedJualanForSession != s.id) {
          _c.askedJualanForSession = s.id;
          final address = await _address(result.suggestion?.name);
          if (!context.mounted) return;
          final answer = await showJualanDiSiniSheet(
            context,
            address: address,
            suggestedName: result.suggestion?.name,
          );
          if (answer != null) await _mangkalWith(answer);
          return;
        }
        if (s.mode == SaleMode.mangkal && s.spot != null) {
          // H20 dulu (sekali), lalu toast — agar toast tidak menutupi tombol H20.
          await ensureBackgroundOnce();
          _toast(_l10n.toastMangkalAt(s.spot!.name), icon: Icons.storefront);
        }
    }
  }

  /// Segmen Keliling | Mangkal.
  Future<void> switchMode(SaleMode mode) async {
    final outcome = await _c.changeMode(mode);
    if (!context.mounted) return;
    await _afterMode(outcome, mode);
  }

  Future<void> _mangkalWith(PlaceAnswer answer) async {
    final outcome = await _c.changeMode(
      SaleMode.mangkal,
      newSpot: answer.place,
    );
    if (!context.mounted) return;
    if (outcome is ModeDone && answer.photoPath != null) {
      final spot = outcome.result.session.spot;
      if (spot != null) {
        try {
          await ref
              .read(spotRepositoryProvider)
              .update(spot.id, SpotUpdate(photoPath: answer.photoPath));
        } on KlApiException catch (_) {
          _toast(_l10n.photoUploadFailed);
        }
      }
    }
    if (!context.mounted) return;
    await _afterMode(outcome, SaleMode.mangkal);
  }

  Future<void> _afterMode(ModeOutcome outcome, SaleMode mode) async {
    switch (outcome) {
      case ModeNoPosition():
        _toast(_l10n.positionUnavailable);
      case ModeFailed(:final error):
        if (error.hasCode(ErrorCode.BATAS_TERCAPAI)) {
          await showKlConfirmDialog(
            context,
            title: _l10n.spotsLimitTitle(10),
            body: error.message,
            confirmLabel: _l10n.understood,
            tone: KlConfirmTone.primary,
          );
        } else {
          _toast(_errorText(error));
        }
      case ModeDone(:final result):
        if (result.askMangkalDiSini) {
          final address = await _address(result.suggestion?.name);
          if (!context.mounted) return;
          final answer = await showMangkalDiSiniSheet(
            context,
            address: address,
            suggestedName: result.suggestion?.name,
          );
          if (answer != null) await _mangkalWith(answer);
          return;
        }
        final s = result.session;
        if (s.mode == SaleMode.mangkal && s.spot != null) {
          await ensureBackgroundOnce();
          _toast(_l10n.toastMangkalAt(s.spot!.name), icon: Icons.storefront);
          if (result.autoRemovedName != null) {
            await Future<void>.delayed(const Duration(milliseconds: 1500));
            _toast(_l10n.toastSpotRemoved(result.autoRemovedName!));
          }
        } else if (mode == SaleMode.keliling) {
          _toast(_l10n.toastKeliling, icon: Icons.directions_walk_rounded);
        }
    }
  }

  Future<void> hereNow() async {
    final e = await _c.hereNow();
    if (e == null) {
      _toast(_l10n.toastLocationSent, icon: Icons.my_location_rounded);
    } else {
      _toast(e.isOffline ? _l10n.locNoInternet : _l10n.positionUnavailable);
    }
  }

  /// H18 dialog dalam app.
  Future<void> askMove() async {
    final s = ref.read(homeControllerProvider).session;
    final spot = s?.spot;
    if (s == null || spot == null) return;
    final pos = _c.lastPosition;
    final distance = pos == null
        ? null
        : Geolocator.distanceBetween(
            spot.lat,
            spot.lng,
            pos.lat,
            pos.lng,
          ).round();
    final choice = await showMoveQuestionDialog(
      context,
      spotName: spot.name,
      distanceM: distance != null && distance > 0 ? distance : null,
    );
    if (choice != null) await answerMove(choice);
  }

  Future<void> answerMove(MoveChoice choice) async {
    final e = await _c.answerMove(choice);
    if (!context.mounted) return;
    if (e != null) {
      _toast(_errorText(e));
      return;
    }
    final s = ref.read(homeControllerProvider).session;
    switch (choice) {
      case MoveChoice.mangkalHere:
        _toast(_l10n.toastMangkalAt(s?.spot?.name ?? ''));
      case MoveChoice.keliling:
        _toast(_l10n.toastKeliling);
      case MoveChoice.stop:
        _toast(_l10n.toastStoppedShort);
    }
  }

  Future<void> _guard(
    Future<bool> Function() action,
    String okText, {
    IconData? icon,
  }) async {
    try {
      final sent = await action();
      _toast(sent ? okText : _l10n.toastQueued, icon: icon);
    } on KlApiException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> pause() =>
      _guard(_c.pause, _l10n.toastResting, icon: Icons.free_breakfast_outlined);

  Future<void> resume() => _guard(_c.resume, _l10n.toastResumed);

  /// Tombol Berhenti di kartu: tanpa dialog (v2.2).
  Future<void> stop() => _guard(_c.stop, _l10n.toastStopped);

  /// [Berhenti] dari notifikasi permanen: dialog dulu (KPT-162).
  Future<void> confirmStopFromNotification() async {
    if (ref.read(homeControllerProvider).session == null) return;
    final yes = await showStopFromNotificationDialog(context);
    if (yes && context.mounted) await stop();
  }

  Future<void> setDeliveryNow(bool on) => _guard(
    () => _c.setDeliveryNow(on),
    on ? _l10n.toastDeliveryOn : _l10n.toastDeliveryOff,
  );
}
