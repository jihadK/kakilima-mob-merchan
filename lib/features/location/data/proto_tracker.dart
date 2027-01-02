import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter_foreground_task/flutter_foreground_task.dart' as fft;
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:native_geofence/native_geofence.dart' as ng;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../home/domain/home_summary.dart';
import 'proto_log.dart';
import 'session_tracker.dart';

/// Kanal notifikasi — **hanya app Pedagang** (CLAUDE.md).
abstract final class MerchantChannels {
  /// Permanen selama Keliling (layanan latar), tanpa suara.
  static const session = 'kl_sesi';

  /// Heads-up "Anda pindah tempat?" / "Masih berjualan?".
  static const location = 'kl_lokasi';
}

abstract final class _Ids {
  static const serviceId = 7100;
  static const moveNotif = 7101;
  static const stillNotif = 7102;
  static const stopKey = 'kl_proto_stop_requested';
  static const spotNameKey = 'kl_proto_spot_name';
  static const geofencePrefix = 'kl-tempat-';

  static const actMoveMangkal = 'pindah_mangkal';
  static const actMoveKeliling = 'pindah_keliling';
  static const actMoveStop = 'pindah_berhenti';
  static const actStillYes = 'masih_jualan';
  static const actStillStop = 'masih_berhenti';
}

/// Parameter purwarupa (PLAN-02 §0.4; nanti dari E10 `params`).
abstract final class ProtoParams {
  static const intervalMs = 30000;
  static const minDistanceM = 50.0;
}

AppLocalizations get _l10n => lookupAppLocalizations(const Locale('id'));

final _events = StreamController<TrackerEvent>.broadcast();
final _fln = fln.FlutterLocalNotificationsPlugin();

const _androidInit = fln.AndroidInitializationSettings('@mipmap/ic_launcher');

/// Dipanggil sekali dari `main()` bila `KL_LOKASI_PROTO=true` (dev).
Future<void> initLocationPrototype() async {
  fft.FlutterForegroundTask.initCommunicationPort();
  final l10n = _l10n;
  fft.FlutterForegroundTask.init(
    androidNotificationOptions: fft.AndroidNotificationOptions(
      channelId: MerchantChannels.session,
      channelName: l10n.channelSession,
      channelDescription: l10n.channelSessionDesc,
      onlyAlertOnce: true,
    ),
    iosNotificationOptions: const fft.IOSNotificationOptions(
      showNotification: false,
      playSound: false,
    ),
    foregroundTaskOptions: fft.ForegroundTaskOptions(
      eventAction: fft.ForegroundTaskEventAction.repeat(ProtoParams.intervalMs),
      allowWakeLock: true,
    ),
  );
  await _fln.initialize(
    settings: const fln.InitializationSettings(android: _androidInit),
    onDidReceiveNotificationResponse: _onForegroundResponse,
    onDidReceiveBackgroundNotificationResponse: protoNotificationBackground,
  );
  final android = _fln
      .resolvePlatformSpecificImplementation<
        fln.AndroidFlutterLocalNotificationsPlugin
      >();
  await android?.createNotificationChannel(
    fln.AndroidNotificationChannel(
      MerchantChannels.location,
      l10n.channelLocation,
      description: l10n.channelLocationDesc,
      importance: fln.Importance.high,
    ),
  );
  try {
    await ng.NativeGeofenceManager.instance.initialize();
  } catch (e) {
    await ProtoLog.add('geofence', 'gagal inisialisasi: $e');
  }
  await ProtoLog.add('app', 'purwarupa lokasi siap');
}

TrackerEvent? _eventForAction(String? id) => switch (id) {
  _Ids.actMoveMangkal => const MoveAnswered(MoveChoice.mangkalHere),
  _Ids.actMoveKeliling => const MoveAnswered(MoveChoice.keliling),
  _Ids.actMoveStop => const MoveAnswered(MoveChoice.stop),
  _Ids.actStillYes => const StillSellingAnswered(stillSelling: true),
  _Ids.actStillStop => const StillSellingAnswered(stillSelling: false),
  _ => null,
};

void _onForegroundResponse(fln.NotificationResponse r) {
  final e = _eventForAction(r.actionId);
  unawaited(ProtoLog.add('notif', 'aksi "${r.actionId ?? 'ketuk'}" (app)'));
  if (e != null) _events.add(e);
}

/// Aksi notifikasi saat app tertutup: purwarupa hanya mencatat (E25 di latar
/// menunggu token pedagang, KPT-119).
@pragma('vm:entry-point')
void protoNotificationBackground(fln.NotificationResponse r) {
  DartPluginRegistrant.ensureInitialized();
  unawaited(
    ProtoLog.add(
      'notif',
      'aksi "${r.actionId ?? 'ketuk'}" di latar (tidak dikirim)',
    ),
  );
}

// ---------------------------------------------------------------- Keliling

/// Titik masuk layanan latar Keliling.
@pragma('vm:entry-point')
void protoKelilingCallback() {
  fft.FlutterForegroundTask.setTaskHandler(_KelilingHandler());
}

class _KelilingHandler extends fft.TaskHandler {
  Position? _lastSent;

  @override
  Future<void> onStart(DateTime timestamp, fft.TaskStarter starter) async {
    await ProtoLog.add('keliling', 'layanan mulai (${starter.name})');
    await _tick();
  }

  @override
  void onRepeatEvent(DateTime timestamp) => unawaited(_tick());

  Future<void> _tick() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        await ProtoLog.add('keliling', 'GPS mati — lokasi tidak terkirim');
        return;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final last = _lastSent;
      final moved = last == null
          ? null
          : Geolocator.distanceBetween(
              last.latitude,
              last.longitude,
              p.latitude,
              p.longitude,
            );
      // Kirim tiap interval (30 dtk) — jarak dicatat untuk menilai 50 m.
      _lastSent = p;
      await ProtoLog.add(
        'keliling',
        'E24 PERIODIC (simulasi) ${ProtoLog.coord(p.latitude, p.longitude)} '
            '±${p.accuracy.round()} m'
            '${moved == null ? '' : ' · geser ${moved.round()} m'}'
            '${moved != null && moved < ProtoParams.minDistanceM ? ' (< 50 m)' : ''}',
      );
    } catch (e) {
      await ProtoLog.add('keliling', 'posisi gagal: ${e.runtimeType}');
    }
  }

  @override
  void onNotificationButtonPressed(String id) {
    if (id != 'berhenti') return;
    unawaited(ProtoLog.add('keliling', 'tombol Berhenti ditekan → buka app'));
    unawaited(
      fft.FlutterForegroundTask.saveData(key: _Ids.stopKey, value: true),
    );
    fft.FlutterForegroundTask.sendDataToMain({'event': 'berhenti'});
    fft.FlutterForegroundTask.launchApp('/beranda');
  }

  @override
  void onNotificationPressed() =>
      fft.FlutterForegroundTask.launchApp('/beranda');

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) => ProtoLog.add(
    'keliling',
    'layanan berhenti${isTimeout ? ' (timeout)' : ''}',
  );
}

// ---------------------------------------------------------------- Mangkal

/// Callback geofence (isolate latar): keluar → heads-up 3 tombol, masuk lagi
/// sebelum dijawab → notifikasi ditarik (AT2-43).
@pragma('vm:entry-point')
Future<void> protoGeofenceCallback(ng.GeofenceCallbackParams params) async {
  DartPluginRegistrant.ensureInitialized();
  final where = params.location == null
      ? ''
      : ' ${ProtoLog.coord(params.location!.latitude, params.location!.longitude)}';
  await ProtoLog.add('geofence', '${params.event.name}$where');
  final plugin = fln.FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    settings: const fln.InitializationSettings(android: _androidInit),
  );
  if (params.event == ng.GeofenceEvent.exit) {
    final prefs = await SharedPreferences.getInstance();
    await _showMove(plugin, prefs.getString(_Ids.spotNameKey) ?? '-');
  } else if (params.event == ng.GeofenceEvent.enter) {
    await plugin.cancel(id: _Ids.moveNotif);
  }
}

Future<void> _showMove(
  fln.FlutterLocalNotificationsPlugin plugin,
  String spot,
) {
  final l10n = _l10n;
  return plugin.show(
    id: _Ids.moveNotif,
    title: l10n.moveTitle,
    body: l10n.moveBody(spot),
    notificationDetails: fln.NotificationDetails(
      android: fln.AndroidNotificationDetails(
        MerchantChannels.location,
        l10n.channelLocation,
        channelDescription: l10n.channelLocationDesc,
        importance: fln.Importance.high,
        priority: fln.Priority.high,
        category: fln.AndroidNotificationCategory.status,
        actions: [
          fln.AndroidNotificationAction(
            _Ids.actMoveMangkal,
            l10n.moveMangkalHere,
          ),
          fln.AndroidNotificationAction(
            _Ids.actMoveKeliling,
            l10n.moveKeliling,
          ),
          fln.AndroidNotificationAction(_Ids.actMoveStop, l10n.moveStop),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- Tracker

/// Purwarupa [SessionTracker] di HP sungguhan; semua kejadian ke [ProtoLog].
class ProtoSessionTracker implements SessionTracker {
  ProtoSessionTracker() {
    fft.FlutterForegroundTask.addTaskDataCallback(_onTaskData);
  }

  String? _geofenceId;

  void _onTaskData(Object data) {
    if (data is Map && data['event'] == 'berhenti') {
      unawaited(fft.FlutterForegroundTask.removeData(key: _Ids.stopKey));
      _events.add(const StopRequested());
    }
  }

  void dispose() =>
      fft.FlutterForegroundTask.removeTaskDataCallback(_onTaskData);

  @override
  Stream<TrackerEvent> get events => _events.stream;

  /// App dibuka lewat tombol Berhenti saat isolate utama belum hidup.
  @override
  Future<bool> takeLaunchStopRequest() async {
    final v = await fft.FlutterForegroundTask.getData<bool>(key: _Ids.stopKey);
    if (v != true) return false;
    await fft.FlutterForegroundTask.removeData(key: _Ids.stopKey);
    return true;
  }

  @override
  Future<void> sync(ActiveSession? session) async {
    if (session == null) {
      await _stopKeliling();
      await _stopGeofence();
      await _fln.cancel(id: _Ids.moveNotif);
      await _fln.cancel(id: _Ids.stillNotif);
      return;
    }
    if (session.mode == SaleMode.keliling) {
      await _stopGeofence();
      await _startKeliling();
    } else {
      await _stopKeliling();
      final spot = session.spot;
      if (spot != null) {
        await _startGeofence(spot, session.geofenceRadiusM.toDouble());
      }
    }
  }

  Future<void> _startKeliling() async {
    if (await fft.FlutterForegroundTask.isRunningService) return;
    final perm = await fft.FlutterForegroundTask.checkNotificationPermission();
    if (perm != fft.NotificationPermission.granted) {
      await fft.FlutterForegroundTask.requestNotificationPermission();
    }
    final l10n = _l10n;
    final r = await fft.FlutterForegroundTask.startService(
      serviceId: _Ids.serviceId,
      serviceTypes: const [fft.ForegroundServiceTypes.location],
      notificationTitle: l10n.notifKelilingTitle,
      notificationText: l10n.notifKelilingBody,
      notificationButtons: [
        fft.NotificationButton(id: 'berhenti', text: l10n.stop),
      ],
      notificationInitialRoute: '/beranda',
      callback: protoKelilingCallback,
    );
    await ProtoLog.add(
      'keliling',
      r is fft.ServiceRequestSuccess
          ? 'minta layanan mulai'
          : 'layanan gagal: ${(r as fft.ServiceRequestFailure).error}',
    );
  }

  Future<void> _stopKeliling() async {
    if (!await fft.FlutterForegroundTask.isRunningService) return;
    await fft.FlutterForegroundTask.stopService();
  }

  Future<void> _startGeofence(ActiveSpot spot, double radius) async {
    final id = '${_Ids.geofencePrefix}${spot.id}';
    if (_geofenceId == id) return;
    await _stopGeofence();
    if (!await Geolocator.checkPermission().then(
      (p) => p == LocationPermission.always,
    )) {
      await ProtoLog.add(
        'geofence',
        'dilewati: izin lokasi latar belum ada (dialog dalam app, BR-LOK-10)',
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_Ids.spotNameKey, spot.name);
    try {
      await ng.NativeGeofenceManager.instance.createGeofence(
        ng.Geofence(
          id: id,
          location: ng.Location(latitude: spot.lat, longitude: spot.lng),
          radiusMeters: radius,
          triggers: const {ng.GeofenceEvent.enter, ng.GeofenceEvent.exit},
          iosSettings: const ng.IosGeofenceSettings(),
          androidSettings: const ng.AndroidGeofenceSettings(
            initialTriggers: {},
            notificationResponsiveness: Duration(seconds: 30),
          ),
        ),
        protoGeofenceCallback,
      );
      _geofenceId = id;
      await ProtoLog.add(
        'geofence',
        'dipasang "${spot.name}" r=${radius.round()} m '
            '${ProtoLog.coord(spot.lat, spot.lng)}',
      );
    } catch (e) {
      await ProtoLog.add('geofence', 'gagal dipasang: $e');
    }
  }

  Future<void> _stopGeofence() async {
    try {
      final ids = await ng.NativeGeofenceManager.instance
          .getRegisteredGeofenceIds();
      if (ids.isEmpty) return;
      await ng.NativeGeofenceManager.instance.removeAllGeofences();
      await ProtoLog.add('geofence', 'dilepas (${ids.length})');
    } catch (e) {
      await ProtoLog.add('geofence', 'gagal dilepas: $e');
    } finally {
      _geofenceId = null;
    }
  }

  @override
  Future<({bool keliling, bool geofence})> status() async {
    final running = await fft.FlutterForegroundTask.isRunningService;
    var fences = 0;
    try {
      fences =
          (await ng.NativeGeofenceManager.instance.getRegisteredGeofenceIds())
              .length;
    } catch (_) {}
    return (keliling: running, geofence: fences > 0);
  }

  @override
  Future<void> testMoveQuestion(String spotName) async {
    await ProtoLog.add('uji', 'tampilkan "Anda pindah tempat?"');
    await _showMove(_fln, spotName);
  }

  @override
  Future<void> testStillSelling({
    required bool keliling,
    String? spotName,
  }) async {
    final l10n = _l10n;
    final end = DateTime.now().add(const Duration(minutes: 10));
    final time =
        '${end.hour.toString().padLeft(2, '0')}.${end.minute.toString().padLeft(2, '0')}';
    await ProtoLog.add('uji', 'tampilkan "Masih berjualan?"');
    await _fln.show(
      id: _Ids.stillNotif,
      title: l10n.notifStillTitle,
      body: keliling
          ? l10n.notifStillKeliling(time)
          : l10n.notifStillMangkal(spotName ?? '-', time),
      notificationDetails: fln.NotificationDetails(
        android: fln.AndroidNotificationDetails(
          MerchantChannels.location,
          l10n.channelLocation,
          channelDescription: l10n.channelLocationDesc,
          importance: fln.Importance.high,
          priority: fln.Priority.high,
          actions: [
            fln.AndroidNotificationAction(_Ids.actStillYes, l10n.notifStillYes),
            fln.AndroidNotificationAction(_Ids.actStillStop, l10n.stop),
          ],
        ),
      ),
    );
  }
}
