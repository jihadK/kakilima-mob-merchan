import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Versi app & zona waktu asli untuk header X-App-Version / X-Timezone.
  final clientInfo = await loadKlClientInfo();
  runApp(
    ProviderScope(
      overrides: [klClientInfoProvider.overrideWithValue(clientInfo)],
      child: const MerchantApp(),
    ),
  );
}
