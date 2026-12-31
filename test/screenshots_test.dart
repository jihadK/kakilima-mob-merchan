// Tangkapan layar untuk dibandingkan dengan mockup
// doc/uiux/mockup/20-plan01-app-pedagang.html. Hanya jalan bila SHOTS_DIR diisi:
//   flutter test test/screenshots_test.dart --dart-define=SHOTS_DIR=<folder>
import 'package:flutter_test/flutter_test.dart';
import 'package:kakilima_core/testing.dart';
import 'package:kakilima_merchant/app/app.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app.dart';

const shotsDir = String.fromEnvironment('SHOTS_DIR');

/// Gambar ulang seluruh pohon render (lapisan lama tergambar tanpa blur).
Future<void> repaintAll(WidgetTester t) async {
  final done = t.binding.reassembleApplication();
  await t.pump();
  await done;
  await t.pump();
}

/// flutter_test mematikan blur bayangan; nyalakan sebentar agar mirip HP asli.
Future<void> shot(WidgetTester t, String name) async {
  debugDisableShadows = false;
  await repaintAll(t);
  try {
    await expectLater(
      find.byType(MerchantApp),
      matchesGoldenFile('pedagang-$name.png'),
    );
  } finally {
    debugDisableShadows = true;
    await repaintAll(t);
  }
}

void main() {
  setUpAll(() async {
    if (shotsDir.isEmpty) return;
    await klLoadTestFonts();
    goldenFileComparator = LocalFileComparator(
      Uri.file('$shotsDir/pedagang.dart'),
    );
    autoUpdateGoldenFiles = true;
  });

  group('pedagang', skip: shotsDir.isEmpty ? 'SHOTS_DIR kosong' : null, () {
    testWidgets('H01 memuat', (t) async {
      final app = await TestApp.pump(
        t,
        settle: false,
        handler: (_) => const FakeReply.hang(),
      );
      await app.settle(t, frames: 5);
      await shot(t, 'h01-memuat');
    });
    testWidgets('H01 offline', (t) async {
      await TestApp.pump(t, handler: (_) => const FakeReply.offline());
      await shot(t, 'h01-offline');
    });
    testWidgets('H02 / H03', (t) async {
      final app = await TestApp.pump(t);
      await shot(t, 'h02-masuk');
      await t.enterText(find.byKey(const Key('kl-phone-field')), '0812 345');
      await t.tap(find.text('Kirim Kode'));
      await app.settle(t);
      await shot(t, 'h02-nomor-salah');
      await t.enterText(
        find.byKey(const Key('kl-phone-field')),
        '0812 3456 7890',
      );
      await t.tap(find.text('Kirim Kode'));
      await app.settle(t);
      await t.enterText(find.byKey(const Key('kl-otp-field')), '482');
      await app.settle(t, frames: 3);
      await shot(t, 'h03-kode');
    });
    testWidgets('H13', (t) async {
      await TestApp.pump(t, appVersion: '0.1.0');
      await shot(t, 'h13-perbarui');
    });
  });
}
