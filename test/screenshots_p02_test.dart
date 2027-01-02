// Tangkapan layar PLAN-02 untuk dibandingkan dengan mockup
// doc/uiux/mockup/24-plan02-app-pedagang.html. Hanya jalan bila SHOTS_DIR diisi:
//   flutter test test/screenshots_p02_test.dart --dart-define=SHOTS_DIR=<folder>
import 'package:flutter_test/flutter_test.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:kakilima_core/testing.dart';
import 'package:kakilima_merchant/app/app.dart';
import 'package:kakilima_merchant/common/fake/fake_lapak_store.dart';
import 'package:kakilima_merchant/features/catalog/data/catalog_repository.dart';
import 'package:kakilima_merchant/features/catalog/domain/catalog_item.dart';
import 'package:kakilima_merchant/features/home/domain/home_summary.dart';
import 'package:kakilima_merchant/features/home/presentation/home_screen.dart';
import 'package:kakilima_merchant/features/home/presentation/session_sheets.dart';
import 'package:kakilima_merchant/features/location/data/location_service.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app.dart';

const shotsDir = String.fromEnvironment('SHOTS_DIR');

Future<void> repaintAll(WidgetTester t) async {
  final done = t.binding.reassembleApplication();
  await t.pump();
  await done;
  await t.pump();
}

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

final _vertical = find.byWidgetPredicate(
  (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
);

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

/// Gulir daftar utama ke bawah.
Future<void> scrollDown(WidgetTester t, TestApp app, double dy) async {
  await t.drag(_vertical.first, Offset(0, -dy));
  await app.settle(t, frames: 5);
}

FakeLapakStore store() => FakeLapakStore(latency: Duration.zero);

const _sdn = ActiveSpot(
  id: 210,
  name: 'Depan SDN 3 Sukajadi',
  lat: -6.8902,
  lng: 107.593,
  landmark: 'Sebelah warung Bu Ani',
);

ActiveSession session({
  SaleMode mode = SaleMode.keliling,
  SellingState state = SellingState.selling,
  bool visible = true,
  UnseenReason? reason,
  bool otherDevice = false,
  Duration sinceLocation = Duration.zero,
}) {
  final now = DateTime.now();
  return ActiveSession(
    id: 77,
    startedAt: now.subtract(const Duration(minutes: 38)),
    state: state,
    mode: mode,
    position: const GeoPosition(-6.8902, 107.593),
    locationAt: now.subtract(sinceLocation),
    spot: mode == SaleMode.mangkal ? _sdn : null,
    deliveryNow: true,
    deliveryToggleVisible: true,
    autoEndAt: now.add(const Duration(hours: 1)),
    visibleToBuyers: visible,
    hiddenReason: reason,
    pendingMoveQuestion: false,
    otherDeviceActive: otherDevice,
    scheduleEndLabel: mode == SaleMode.mangkal ? '21.00' : null,
  );
}

FakeLapakStore withSession(ActiveSession s) => store()..session = s;

/// Repository katalog yang selalu gagal (keadaan galat / offline).
class _FailingCatalog implements CatalogRepository {
  _FailingCatalog(this.error);

  final KlApiException error;

  @override
  Future<Catalog> list() async => throw error;
  @override
  Future<CatalogItem> create(CatalogDraft draft) async => throw error;
  @override
  Future<CatalogItem> update(
    int id,
    CatalogDraft draft, {
    DateTime? updatedAt,
  }) async => throw error;
  @override
  Future<void> delete(int id) async => throw error;
  @override
  Future<CatalogItem> setAvailability(
    int id, {
    required bool available,
  }) async => throw error;
  @override
  Future<Catalog> reorder(List<int> ids) async => throw error;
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

  group('PLAN-02a', skip: shotsDir.isEmpty ? 'SHOTS_DIR kosong' : null, () {
    testWidgets('H07 baris Dagangan', (t) async {
      await TestApp.pump(t, demo: true, store: store());
      await shot(t, 'h07-dagangan');
    });
    testWidgets('H07 katalog kosong', (t) async {
      await TestApp.pump(
        t,
        demo: true,
        store: FakeLapakStore.empty(latency: Duration.zero),
      );
      await shot(t, 'h07-dagangan-kosong');
    });
    testWidgets('H07 memuat', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        settle: false,
        store: FakeLapakStore(latency: const Duration(minutes: 5)),
      );
      await app.settle(t, frames: 8);
      await shot(t, 'h07-memuat');
      await t.pump(const Duration(minutes: 6));
    });
    testWidgets('H22 Dagangan', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Dagangan');
      await shot(t, 'h22-dagangan');
      await scrollDown(t, app, 600);
      await shot(t, 'h22-dagangan-bawah');
    });
    testWidgets('H22 urutkan', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Dagangan');
      await tapKey(t, app, 'sort-start');
      await t.tap(find.byTooltip('Naikkan Bakso telur'));
      await app.settle(t, frames: 3);
      await shot(t, 'h22-urutkan');
    });
    testWidgets('H22 stok 0 → lembar', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Dagangan');
      await tapKey(t, app, 'avail-905');
      await shot(t, 'h22-stok0');
    });
    testWidgets('H22 kosong', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: FakeLapakStore.empty(latency: Duration.zero),
      );
      await tapText(t, app, 'Dagangan');
      await shot(t, 'h22-kosong');
    });
    testWidgets('H22 gagal memuat', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: store(),
        overrides: [
          catalogRepositoryProvider.overrideWithValue(
            _FailingCatalog(
              const KlApiException(
                kind: KlErrorKind.server,
                message: KlErrorMessages.server,
              ),
            ),
          ),
        ],
      );
      await tapText(t, app, 'Dagangan');
      await shot(t, 'h22-gagal');
    });
    testWidgets('H22 offline', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Dagangan');
      app.container.read(klOnlineProvider.notifier).report(online: false);
      await app.settle(t, frames: 3);
      await shot(t, 'h22-offline');
    });
    testWidgets('H23 tambah: baru, galat, isian lain', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Dagangan');
      await tapKey(t, app, 'add-product');
      await shot(t, 'h23-baru');
      await t.enterText(find.byKey(const Key('product-name')), 'B');
      await t.enterText(find.byKey(const Key('product-price')), '50');
      await tapKey(t, app, 'product-save');
      await shot(t, 'h23-galat');
      await t.enterText(find.byKey(const Key('product-name')), 'Bakso urat');
      await t.enterText(find.byKey(const Key('product-price')), '15000');
      await app.settle(t, frames: 3);
      await tapText(t, app, 'Isian lain (boleh dikosongkan)');
      await tapText(t, app, 'mangkuk');
      await shot(t, 'h23-terisi-isian-lain');
    });
    testWidgets('H23 ubah: diubah Admin, hapus?', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Dagangan');
      await tapText(t, app, 'Bakso telur');
      await shot(t, 'h23-ubah-diubah-admin');
      await tapKey(t, app, 'delete-product');
      await shot(t, 'h23-hapus');
    });
    testWidgets('H23 ubah: disembunyikan Admin', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Dagangan');
      await tapText(t, app, 'Paket hemat 10 bakso');
      await shot(t, 'h23-disembunyikan');
    });
    testWidgets('H23 izin kamera ditolak', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: store(),
        photos: FakePhotoPicker(const KlPhotoDenied(KlPhotoSource.camera)),
      );
      await tapText(t, app, 'Dagangan');
      await tapKey(t, app, 'add-product');
      await tapText(t, app, 'Ambil Foto');
      await shot(t, 'h23-kamera-ditolak');
    });
    testWidgets('H24 Pengaturan Lapak', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Akun');
      await tapKey(t, app, 'row-settings');
      await shot(t, 'h24-pengaturan');
      await scrollDown(t, app, 700);
      await shot(t, 'h24-pengaturan-bawah');
      await tapText(t, app, 'Minta ubah lewat Admin');
      await shot(t, 'h24-minta-ubah-admin');
    });
    testWidgets('H24 antar mati', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Akun');
      await tapKey(t, app, 'row-settings');
      await tapKey(t, app, 'delivery-enabled');
      await shot(t, 'h24-antar-mati');
    });
    testWidgets('H25 tempat & simpan tempat', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: store(),
        location: FakeLocationService(
          position: const GeoPosition(-6.8801, 107.6012),
          address: 'Jl. Cipedes Tengah, depan Masjid Al-Ikhlas, Cipedes',
        ),
      );
      await tapText(t, app, 'Akun');
      await tapKey(t, app, 'row-spots');
      await shot(t, 'h25-tempat');
      await tapKey(t, app, 'add-spot');
      await shot(t, 'h25-simpan-tempat');
      await tapKey(t, app, 'save-spot');
      await shot(t, 'h25-tersimpan');
    });
    testWidgets('H25 kosong', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: FakeLapakStore.empty(latency: Duration.zero),
      );
      await tapText(t, app, 'Akun');
      await tapKey(t, app, 'row-spots');
      await shot(t, 'h25-kosong');
    });
    testWidgets('H26 ubah tempat & jadwal', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Akun');
      await tapKey(t, app, 'row-spots');
      await tapText(t, app, 'Pasar Malam Sederhana');
      await shot(t, 'h26-ubah-tempat');
      await scrollDown(t, app, 650);
      await shot(t, 'h26-jadwal-lewat-malam');
      await tapKey(t, app, 'add-schedule');
      await tapKey(t, app, 'add-schedule');
      await tapKey(t, app, 'spot-save');
      await reveal(t, find.textContaining('Jam bertumpuk'));
      await shot(t, 'h26-bertumpuk');
      await tapText(t, app, '21.00');
      await shot(t, 'h26-pilih-jam');
    });
    testWidgets('H11 Akun & H10 Notifikasi', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapText(t, app, 'Akun');
      await shot(t, 'h11-akun');
      await tapText(t, app, 'Notifikasi');
      await shot(t, 'h10-notifikasi');
    });
  });

  group('PLAN-02b', skip: shotsDir.isEmpty ? 'SHOTS_DIR kosong' : null, () {
    testWidgets('H07 keliling', (t) async {
      await TestApp.pump(t, demo: true, store: withSession(session()));
      await shot(t, 'h07-keliling');
    });
    testWidgets('H07 mangkal', (t) async {
      await TestApp.pump(
        t,
        demo: true,
        store: withSession(session(mode: SaleMode.mangkal)),
      );
      await shot(t, 'h07-mangkal');
    });
    testWidgets('H07 istirahat', (t) async {
      await TestApp.pump(
        t,
        demo: true,
        store: withSession(
          session(mode: SaleMode.mangkal, state: SellingState.resting),
        ),
      );
      await shot(t, 'h07-istirahat');
    });
    testWidgets('H07 tak terlihat · keliling', (t) async {
      await TestApp.pump(
        t,
        demo: true,
        store: withSession(
          session(
            visible: false,
            reason: UnseenReason.staleLocation,
            sinceLocation: const Duration(minutes: 13),
          ),
        ),
      );
      await shot(t, 'h07-tak-terlihat-keliling');
    });
    testWidgets('H07 tak terlihat · mangkal + HP lain', (t) async {
      await TestApp.pump(
        t,
        demo: true,
        store: withSession(
          session(
            mode: SaleMode.mangkal,
            visible: false,
            reason: UnseenReason.unansweredMove,
            otherDevice: true,
          ),
        ),
      );
      await shot(t, 'h07-tak-terlihat-mangkal-hp-lain');
    });
    testWidgets('H07 offline saat jualan', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: withSession(session()),
      );
      app.container.read(klOnlineProvider.notifier).report(online: false);
      await app.settle(t, frames: 3);
      await shot(t, 'h07-offline-jualan');
    });
    testWidgets('H07 offline belum jualan', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      app.container.read(klOnlineProvider.notifier).report(online: false);
      await app.settle(t, frames: 3);
      await shot(t, 'h07-offline');
    });
    testWidgets('H27 GPS mati / izin dicabut', (t) async {
      await TestApp.pump(
        t,
        demo: true,
        store: withSession(session()),
        location: FakeLocationService(gpsOn: false),
      );
      await shot(t, 'h27-gps-mati');
    });
    testWidgets('H27 izin dicabut', (t) async {
      await TestApp.pump(
        t,
        demo: true,
        store: withSession(session()),
        location: FakeLocationService(access: LocationAccess.denied),
      );
      await shot(t, 'h27-izin-dicabut');
    });
    testWidgets('H16 Jualan di sini?', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: store(),
        location: FakeLocationService(
          position: const GeoPosition(-6.95, 107.7),
        ),
      );
      await tapKey(t, app, 'start-selling');
      await shot(t, 'h16-jualan-di-sini');
    });
    testWidgets('H17 Mangkal di sini?', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: withSession(session()),
        location: FakeLocationService(
          position: const GeoPosition(-6.95, 107.7),
          address: 'Jl. Cipedes Tengah, depan Masjid Al-Ikhlas, Cipedes',
        ),
      );
      await tapText(t, app, 'Mangkal');
      await shot(t, 'h17-mangkal-di-sini');
      await tapText(t, app, 'Isian lain (boleh dikosongkan)');
      await shot(t, 'h17-isian-lain');
    });
    testWidgets('H18 Anda pindah tempat? (dialog)', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: withSession(session(mode: SaleMode.mangkal)),
      );
      final ctx = t.element(find.byType(HomeScreen));
      showMoveQuestionDialog(ctx, spotName: _sdn.name, distanceM: 300);
      await app.settle(t, frames: 5);
      await shot(t, 'h18-pindah-tempat');
    });
    testWidgets('H19 izin lokasi & ditolak', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: store(),
        location: FakeLocationService(
          access: LocationAccess.denied,
          afterRequest: LocationAccess.denied,
        ),
      );
      await tapKey(t, app, 'start-selling');
      await shot(t, 'h19-izin-lokasi');
      await tapKey(t, app, 'perm-allow');
      await shot(t, 'h19-ditolak');
    });
    testWidgets('H20 lokasi latar', (t) async {
      final app = await TestApp.pump(t, demo: true, store: store());
      await tapKey(t, app, 'start-selling');
      await shot(t, 'h20-lokasi-latar');
    });
    testWidgets('H21 Berhenti dari notifikasi → dialog', (t) async {
      final app = await TestApp.pump(
        t,
        demo: true,
        store: withSession(session()),
      );
      final ctx = t.element(find.byType(HomeScreen));
      showStopFromNotificationDialog(ctx);
      await app.settle(t, frames: 5);
      await shot(t, 'h21-berhenti-dialog');
    });
    testWidgets('H28 diakhiri otomatis / Admin', (t) async {
      await TestApp.pump(
        t,
        demo: true,
        store: store()
          ..lastEnd = SessionEnd(
            reason: EndReason.noLocation,
            endedAt: DateTime(2027, 1, 2, 17, 10),
            text: '',
            lastLocationAt: DateTime(2027, 1, 2, 16, 10),
          ),
      );
      await shot(t, 'h28-otomatis');
    });
    testWidgets('H28 dihentikan Admin', (t) async {
      await TestApp.pump(
        t,
        demo: true,
        store: store()
          ..lastEnd = SessionEnd(
            reason: EndReason.admin,
            endedAt: DateTime(2027, 1, 2, 22, 40),
            text: '',
          ),
      );
      await shot(t, 'h28-admin');
    });
  });
}
