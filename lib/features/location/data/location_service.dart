import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../home/domain/home_summary.dart';

/// Status izin lokasi.
enum LocationAccess {
  granted,

  /// Belum ditanya / ditolak sekali: boleh diminta lagi.
  denied,

  /// Ditolak permanen: hanya bisa dari Pengaturan HP.
  blocked,
}

/// Masalah lokasi saat sesi (H27).
enum LocationProblem { gpsOff, permissionRevoked }

/// Izin & posisi HP untuk app Pedagang. Lokasi latar **hanya** di app ini
/// (Mangkal/geofence, BR-LOK-10) dan hanya diminta setelah layar H20.
abstract interface class LocationService {
  Future<LocationAccess> whenInUseStatus();
  Future<LocationAccess> requestWhenInUse();
  Future<bool> backgroundGranted();
  Future<LocationAccess> requestBackground();
  Future<bool> serviceEnabled();
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();

  /// Posisi sekarang; maks. [timeout], lalu posisi terakhir yang ada (SPEC H07
  /// Mulai Jualan). Null bila tidak ada sama sekali.
  Future<GeoPosition?> current({Duration timeout});

  /// Nama jalan/tempat dari geocoder bawaan HP (KPT-148); null bila gagal.
  Future<String?> addressOf(GeoPosition p);
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => const DeviceLocationService(),
);

class DeviceLocationService implements LocationService {
  const DeviceLocationService();

  static LocationAccess _map(PermissionStatus s) => switch (s) {
    PermissionStatus.granted ||
    PermissionStatus.limited => LocationAccess.granted,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted => LocationAccess.blocked,
    _ => LocationAccess.denied,
  };

  @override
  Future<LocationAccess> whenInUseStatus() async =>
      _map(await Permission.locationWhenInUse.status);

  @override
  Future<LocationAccess> requestWhenInUse() async =>
      _map(await Permission.locationWhenInUse.request());

  @override
  Future<bool> backgroundGranted() => Permission.locationAlways.isGranted;

  @override
  Future<LocationAccess> requestBackground() async =>
      _map(await Permission.locationAlways.request());

  @override
  Future<bool> serviceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  @override
  Future<GeoPosition?> current({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return await _last();
      final p = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: timeout,
        ),
      );
      return GeoPosition(
        p.latitude,
        p.longitude,
        accuracyM: p.accuracy.round(),
      );
    } catch (_) {
      return await _last();
    }
  }

  Future<GeoPosition?> _last() async {
    try {
      final p = await Geolocator.getLastKnownPosition();
      return p == null
          ? null
          : GeoPosition(p.latitude, p.longitude, accuracyM: p.accuracy.round());
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> addressOf(GeoPosition p) async {
    try {
      final list = await Geocoding(locale: const Locale('id', 'ID'))
          .placemarkFromCoordinates(p.lat, p.lng)
          .timeout(const Duration(seconds: 6));
      if (list.isEmpty) return null;
      final m = list.first;
      final parts = <String>[
        for (final s in [m.street, m.subLocality, m.locality])
          if (s != null && s.trim().isNotEmpty) s.trim(),
      ];
      return parts.isEmpty ? null : parts.toSet().join(', ');
    } catch (_) {
      return null;
    }
  }
}
