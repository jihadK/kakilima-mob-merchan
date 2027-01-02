import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/dev_flags.dart';
import 'features/location/data/proto_tracker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // Versi app, zona waktu, id instalasi untuk header X-App-* / X-Install-Id.
  final clientInfo = await loadKlClientInfo(app: AppId.MERCHANT, prefs: prefs);
  // Purwarupa lokasi latar (dev saja, PLAN-02 §0.4).
  if (MerchantDevFlags.fromEnvironment(KlEnv.fromEnvironment()).locationProto) {
    await initLocationPrototype();
  }
  runApp(
    ProviderScope(
      overrides: [
        klPrefsProvider.overrideWithValue(prefs),
        klClientInfoProvider.overrideWithValue(clientInfo),
      ],
      child: const MerchantApp(),
    ),
  );
}
