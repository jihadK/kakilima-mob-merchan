import 'package:flutter_test/flutter_test.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:kakilima_core/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('H01 cek E10 (X-App-Id MERCHANT) lalu H02', (tester) async {
    final app = await TestApp.pump(tester);
    final e10 = app.adapter.requests.first;
    expect(e10.uri.path, '/api/v1/app-config');
    expect(e10.headers['X-App-Id'], 'MERCHANT');
    expect(find.text('Masuk untuk mulai jualan'), findsOneWidget);
    expect(find.text('Pedagang'), findsOneWidget);

    final context = tester.element(find.text('Kirim Kode'));
    expect(Theme.of(context).textTheme.bodyMedium?.fontSize, 18);
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(64),
    );
  });

  testWidgets('H02 validasi 9–12 digit setelah +62', (tester) async {
    final app = await TestApp.pump(tester);
    final field = find.byKey(const Key('kl-phone-field'));
    const invalid = 'Nomor HP tidak valid. Contoh: 0812 3456 7890.';

    for (final bad in [
      '0812 345',
      '081234567',
      '08123456789012',
      '021 5551234',
    ]) {
      await tester.enterText(field, bad);
      await tester.tap(find.text('Kirim Kode'));
      await app.settle(tester, frames: 3);
      expect(find.text(invalid), findsOneWidget, reason: bad);
    }

    await tester.enterText(field, '0812345678'); // 9 digit setelah +62
    await tester.tap(find.text('Kirim Kode'));
    await app.settle(tester);
    expect(find.text('Masukkan kode'), findsOneWidget);
    expect(find.textContaining('0812-345-678'), findsOneWidget);
  });

  testWidgets('H03 UI: 6 kotak, kembali = ganti nomor, tidak memanggil API', (
    tester,
  ) async {
    final app = await TestApp.pump(tester);
    await tester.enterText(
      find.byKey(const Key('kl-phone-field')),
      '+62 812-3456-7890',
    );
    await tester.tap(find.text('Kirim Kode'));
    await app.settle(tester);

    await tester.enterText(find.byKey(const Key('kl-otp-field')), '482913');
    await app.settle(tester, frames: 3);
    expect(find.text('482913'.split('').first), findsOneWidget);
    expect(
      find.text(
        KlLocalizations.of(tester.element(find.text('Masukkan kode')))
            .loginNotConnected,
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Ganti nomor'));
    await app.settle(tester);
    expect(find.text('Masuk untuk mulai jualan'), findsOneWidget);
    expect(
      app.adapter.requests.map((r) => r.uri.path),
      everyElement('/api/v1/app-config'),
    );
  });

  testWidgets('versi di bawah min_version → H13', (tester) async {
    await TestApp.pump(tester, appVersion: '0.9.0');
    expect(find.text('Ada versi baru'), findsOneWidget);
    expect(find.text('Perbarui'), findsOneWidget);
  });

  testWidgets('H01 offline ramah → Coba Lagi', (tester) async {
    var online = false;
    final app = await TestApp.pump(
      tester,
      handler: (o) => online ? defaultReply(o) : const FakeReply.offline(),
    );
    expect(find.text('Belum tersambung internet'), findsOneWidget);
    expect(
      find.text('Nyalakan data seluler atau Wi-Fi, lalu coba lagi.'),
      findsOneWidget,
    );
    online = true;
    await tester.tap(find.text('Coba Lagi'));
    await app.settle(tester);
    expect(find.text('Masuk untuk mulai jualan'), findsOneWidget);
  });
}
