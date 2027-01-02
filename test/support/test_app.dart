import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:kakilima_core/testing.dart';
import 'package:kakilima_merchant/app/app.dart';
import 'package:kakilima_merchant/app/dev_flags.dart';
import 'package:kakilima_merchant/common/data_source.dart';
import 'package:kakilima_merchant/common/fake/fake_lapak_store.dart';
import 'package:kakilima_merchant/features/home/domain/home_summary.dart';
import 'package:kakilima_merchant/features/location/data/location_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

FakeReply defaultReply(RequestOptions o) => o.uri.path == '/api/v1/app-config'
    ? const FakeReply(200, klSampleAppConfigJson)
    : const FakeReply(404, {
        'message': 'Data tidak ditemukan.',
        'code': 'TIDAK_DITEMUKAN',
      });

/// Lokasi HP palsu untuk uji (tanpa plugin).
class FakeLocationService implements LocationService {
  FakeLocationService({
    this.access = LocationAccess.granted,
    this.afterRequest = LocationAccess.granted,
    this.background = false,
    this.gpsOn = true,
    this.position = const GeoPosition(-6.8902, 107.593, accuracyM: 8),
    this.address = 'Jl. Sukajadi No. 140, dekat Kantor Pos, Sukajadi',
  });

  LocationAccess access;
  LocationAccess afterRequest;
  bool background;
  bool gpsOn;
  GeoPosition? position;
  String? address;
  int settingsOpened = 0;

  @override
  Future<LocationAccess> whenInUseStatus() async => access;

  @override
  Future<LocationAccess> requestWhenInUse() async => access = afterRequest;

  @override
  Future<bool> backgroundGranted() async => background;

  @override
  Future<LocationAccess> requestBackground() async {
    background = true;
    return LocationAccess.granted;
  }

  @override
  Future<bool> serviceEnabled() async => gpsOn;

  @override
  Future<bool> openAppSettings() async {
    settingsOpened++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    settingsOpened++;
    return true;
  }

  @override
  Future<GeoPosition?> current({Duration timeout = const Duration(seconds: 15)}) async =>
      position;

  @override
  Future<String?> addressOf(GeoPosition p) async => address;
}

/// Pemilih foto palsu: selalu mengembalikan [result].
class FakePhotoPicker implements KlPhotoPickerService {
  FakePhotoPicker([this.result = const KlPickedPhoto(path: 'sample:bakso-urat', bytes: 1000)]);

  KlPhotoPick result;

  @override
  Future<KlPhotoPick> pick(KlPhotoSource source) async => result;
}

class TestApp {
  TestApp._(this.adapter, this.container);

  final FakeAdapter adapter;
  final ProviderContainer container;

  /// [demo] = data palsu repository (sebelum token pedagang ada, KPT-150).
  static Future<TestApp> pump(
    WidgetTester tester, {
    bool settle = true,
    FakeReply Function(RequestOptions)? handler,
    String appVersion = '1.0.0',
    bool demo = false,
    FakeLapakStore? store,
    LocationService? location,
    KlPhotoPickerService? photos,
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1080 / 412;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final adapter = FakeAdapter(handler ?? defaultReply);
    const env = KlEnv(
      flavor: KlFlavor.dev,
      apiBaseUrl: 'http://localhost/api/v1',
    );
    final info = KlClientInfo(app: AppId.MERCHANT, appVersion: appVersion);
    final container = ProviderContainer(
      overrides: [
        klEnvProvider.overrideWithValue(env),
        klClientInfoProvider.overrideWithValue(info),
        klPrefsProvider.overrideWithValue(prefs),
        tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
        dioProvider.overrideWith((ref) {
          final dio = createKlDio(
            env: env,
            tokenStorage: MemoryTokenStorage(),
            clientInfo: info,
          );
          dio.httpClientAdapter = adapter;
          return dio;
        }),
        merchantDevFlagsProvider.overrideWithValue(
          MerchantDevFlags(demo: demo, locationProto: false),
        ),
        fakeLapakStoreProvider.overrideWithValue(
          store ?? FakeLapakStore(latency: Duration.zero),
        ),
        locationServiceProvider.overrideWithValue(
          location ?? FakeLocationService(),
        ),
        klPhotoPickerProvider.overrideWithValue(photos ?? FakePhotoPicker()),
        ...overrides,
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MerchantApp(),
      ),
    );
    final app = TestApp._(adapter, container);
    if (settle) await app.settle(tester);
    return app;
  }

  Future<void> settle(WidgetTester tester, {int frames = 20}) async {
    for (var i = 0; i < frames; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}
