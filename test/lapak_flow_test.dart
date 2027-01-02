import 'package:flutter_test/flutter_test.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:kakilima_merchant/common/fake/fake_lapak_store.dart';
import 'package:kakilima_merchant/features/home/domain/home_summary.dart';
import 'package:kakilima_merchant/features/location/data/location_service.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app.dart';

final _vertical = find.byWidgetPredicate(
  (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
);

/// Gulir daftar utama sampai [f] terbangun & terlihat (ListView malas).
Future<void> reveal(WidgetTester t, Finder f) async {
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(f, 250, scrollable: _vertical.first);
  }
  await t.ensureVisible(f.last);
  await t.pump();
}

Future<void> tapText(WidgetTester t, TestApp app, String text) async {
  final f = find.text(text);
  await reveal(t, f);
  await t.tap(f.last);
  await app.settle(t);
}

Future<void> tapKey(WidgetTester t, TestApp app, String key) async {
  final f = find.byKey(Key(key));
  await reveal(t, f);
  await t.tap(f);
  await app.settle(t);
}

void main() {
  testWidgets('tanpa mode demo tetap ke H02 (tanpa jalan pintas login)', (
    t,
  ) async {
    await TestApp.pump(t);
    expect(find.text('Masuk untuk mulai jualan'), findsOneWidget);
    expect(find.text('Beranda'), findsNothing);
  });

  testWidgets('H07: menu bawah 4 item + baris Dagangan', (t) async {
    final app = await TestApp.pump(t, demo: true);
    for (final label in ['Beranda', 'Dagangan', 'Notifikasi', 'Akun']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.text('Belum berjualan'), findsOneWidget);
    expect(find.text('1 belum ada foto'), findsOneWidget);
    expect(find.text('1 disembunyikan Admin'), findsOneWidget);
    // Tidak ada request ke server selain E10.
    expect(
      app.adapter.requests.where((r) => r.uri.path.contains('/seller')),
      isEmpty,
    );
    await tapText(t, app, 'Ubah');
    expect(find.text('Urutkan'), findsOneWidget);
  });

  testWidgets('H22: geser sakelar → toast "{nama}: Habis"', (t) async {
    final app = await TestApp.pump(t, demo: true);
    await tapText(t, app, 'Dagangan');
    final sw = find.byKey(const Key('avail-901'));
    expect(sw, findsOneWidget);
    await t.tap(sw);
    await app.settle(t);
    expect(find.text('Bakso urat: Habis'), findsOneWidget);
  });

  testWidgets('H22: stok 0 → lembar isi stok → Tersedia', (t) async {
    final app = await TestApp.pump(t, demo: true);
    await tapText(t, app, 'Dagangan');
    await tapKey(t, app, 'avail-905');
    expect(find.text('Isi jumlah stok dulu'), findsOneWidget);
    await tapText(t, app, 'Simpan & Tersedia');
    expect(find.text('Es teh manis: Tersedia'), findsOneWidget);
  });

  testWidgets('H23: validasi lalu simpan tanpa foto', (t) async {
    final app = await TestApp.pump(t, demo: true);
    await tapText(t, app, 'Dagangan');
    await tapText(t, app, 'Tambah dagangan');
    expect(find.text('Tambah dagangan'), findsWidgets);
    await t.enterText(find.byKey(const Key('product-name')), 'B');
    await t.enterText(find.byKey(const Key('product-price')), '50');
    await tapText(t, app, 'Simpan');
    expect(find.text('Nama dagangan 2–60 huruf.'), findsOneWidget);
    expect(find.text('Harga Rp100 sampai Rp10.000.000.'), findsOneWidget);

    await t.enterText(find.byKey(const Key('product-name')), 'Tahu bakso');
    await t.enterText(find.byKey(const Key('product-price')), '3000');
    await app.settle(t, frames: 2);
    expect(find.text('3.000'), findsOneWidget);
    // Tanpa foto: foto dipilih palsu → ganti dengan batal.
    await tapText(t, app, 'Simpan');
    expect(find.text('Tersimpan. Jangan lupa tambah foto ya.'), findsOneWidget);
    expect(find.text('Tahu bakso'), findsOneWidget);
  });

  testWidgets('H23 Ubah: Kembali dengan isian berubah → Buang perubahan?', (
    t,
  ) async {
    final app = await TestApp.pump(t, demo: true);
    await tapText(t, app, 'Dagangan');
    await tapText(t, app, 'Bakso urat');
    expect(find.text('Ubah dagangan'), findsOneWidget);
    await t.enterText(find.byKey(const Key('product-name')), 'Bakso urat besar');
    await app.settle(t, frames: 2);
    await t.tap(find.byTooltip('Kembali'));
    await app.settle(t);
    expect(find.text('Buang perubahan?'), findsOneWidget);
    await tapText(t, app, 'Buang');
    expect(find.text('Urutkan'), findsOneWidget);
  });

  testWidgets('H24: mematikan antar tersimpan seketika', (t) async {
    final app = await TestApp.pump(t, demo: true);
    await tapText(t, app, 'Akun');
    await tapText(t, app, 'Pengaturan Lapak');
    expect(find.text('Ongkir'), findsOneWidget);
    await tapKey(t, app, 'delivery-enabled');
    expect(find.text('Tersimpan'), findsOneWidget);
    expect(find.text('Ongkir'), findsNothing);
  });

  testWidgets('H26: jadwal bertumpuk ditandai sebelum simpan', (t) async {
    final app = await TestApp.pump(t, demo: true);
    await tapText(t, app, 'Akun');
    await tapText(t, app, 'Tempat mangkal saya');
    await tapText(t, app, 'Depan SDN 3 Sukajadi');
    expect(find.text('Ubah tempat'), findsOneWidget);
    await tapKey(t, app, 'add-schedule');
    await tapKey(t, app, 'add-schedule');
    await t.tap(find.byKey(const Key('spot-save')));
    await app.settle(t);
    expect(find.textContaining('Jam bertumpuk pada hari'), findsOneWidget);
  });

  testWidgets('H07 02b: Mulai → Mangkal di tempat → Berhenti tanpa dialog', (
    t,
  ) async {
    final app = await TestApp.pump(t, demo: true);
    await t.tap(find.byKey(const Key('start-selling')));
    await app.settle(t);
    // Pertama Mangkal → H20 sekali.
    expect(find.text('Lokasi saat aplikasi ditutup'), findsOneWidget);
    await tapText(t, app, 'Nanti saja');
    expect(find.text('Sedang mangkal di Depan SDN 3 Sukajadi'), findsOneWidget);
    expect(find.text('Sedang Berjualan'), findsOneWidget);
    await tapKey(t, app, 'stop-selling');
    expect(find.text('Jualan selesai. Sampai besok!'), findsOneWidget);
    expect(find.text('Belum berjualan'), findsOneWidget);
  });

  testWidgets('H16: tempat baru → tampil Keliling + Jualan di sini?', (t) async {
    final app = await TestApp.pump(
      t,
      demo: true,
      location: FakeLocationService(position: const GeoPosition(-6.95, 107.7)),
    );
    await t.tap(find.byKey(const Key('start-selling')));
    await app.settle(t);
    expect(find.text('Anda sudah tampil sebagai Keliling'), findsOneWidget);
    await tapText(t, app, 'Ya, mangkal di sini');
    await tapText(t, app, 'Nanti saja');
    expect(find.textContaining('Sedang mangkal di'), findsOneWidget);
  });

  testWidgets('H19: izin belum ada → layar izin; Nanti saja → kembali', (
    t,
  ) async {
    final loc = FakeLocationService(
      access: LocationAccess.denied,
      afterRequest: LocationAccess.denied,
    );
    final app = await TestApp.pump(t, demo: true, location: loc);
    await t.tap(find.byKey(const Key('start-selling')));
    await app.settle(t);
    expect(find.text('Izinkan lokasi'), findsOneWidget);
    await t.tap(find.byKey(const Key('perm-allow')));
    await app.settle(t);
    expect(find.text('Lokasi belum diizinkan'), findsOneWidget);
    await tapText(t, app, 'Nanti saja');
    expect(find.text('Belum berjualan'), findsOneWidget);
  });

  testWidgets('H18: pertanyaan pindah tertunda muncul saat app dibuka', (
    t,
  ) async {
    final store = FakeLapakStore(latency: Duration.zero);
    final now = DateTime.now();
    store.session = ActiveSession(
      id: 5,
      startedAt: now.subtract(const Duration(hours: 1)),
      state: SellingState.selling,
      mode: SaleMode.mangkal,
      position: const GeoPosition(-6.8930, 107.593),
      locationAt: now,
      spot: const ActiveSpot(
        id: 210,
        name: 'Depan SDN 3 Sukajadi',
        lat: -6.8902,
        lng: 107.593,
      ),
      autoEndAt: now.add(const Duration(hours: 2)),
      visibleToBuyers: false,
      hiddenReason: UnseenReason.unansweredMove,
      pendingMoveQuestion: true,
    );
    final app = await TestApp.pump(t, demo: true, store: store);
    expect(find.text('Anda pindah tempat?'), findsOneWidget);
    await tapText(t, app, 'Keliling');
    expect(find.text('Sedang keliling'), findsOneWidget);
  });

  testWidgets('H28: sesi diakhiri otomatis bisa ditutup', (t) async {
    final store = FakeLapakStore(latency: Duration.zero)
      ..lastEnd = SessionEnd(
        reason: EndReason.noLocation,
        endedAt: DateTime(2027, 1, 2, 17, 10),
        text: '',
        lastLocationAt: DateTime(2027, 1, 2, 16, 10),
      );
    final app = await TestApp.pump(t, demo: true, store: store);
    expect(find.text('Jualan diakhiri otomatis'), findsOneWidget);
    await t.tap(find.byTooltip('Tutup'));
    await app.settle(t);
    expect(find.text('Jualan diakhiri otomatis'), findsNothing);
  });

  testWidgets('H10: jenis baru; Masih berjualan? tidak tampil', (t) async {
    final app = await TestApp.pump(t, demo: true);
    await tapText(t, app, 'Notifikasi');
    expect(find.text('Dagangan disembunyikan Admin'), findsOneWidget);
    await tapText(t, app, 'Dagangan disembunyikan Admin');
    expect(find.text('Urutkan'), findsOneWidget);
  });

  testWidgets('Format Rupiah tanpa spasi', (t) async {
    expect(formatRupiah(12000), 'Rp12.000');
  });
}
