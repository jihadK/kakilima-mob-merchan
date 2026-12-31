import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:kakilima_core/testing.dart';
import 'package:kakilima_merchant/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

FakeReply defaultReply(RequestOptions o) => o.uri.path == '/api/v1/app-config'
    ? const FakeReply(200, klSampleAppConfigJson)
    : const FakeReply(404, {
        'message': 'Data tidak ditemukan.',
        'code': 'TIDAK_DITEMUKAN',
      });

class TestApp {
  TestApp._(this.adapter);

  final FakeAdapter adapter;

  static Future<TestApp> pump(
    WidgetTester tester, {
    bool settle = true,
    FakeReply Function(RequestOptions)? handler,
    String appVersion = '1.0.0',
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
    await tester.pumpWidget(
      ProviderScope(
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
        ],
        child: const MerchantApp(),
      ),
    );
    final app = TestApp._(adapter);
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
