import 'package:flutter_test/flutter_test.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:kakilima_merchant/common/fake/fake_lapak_store.dart';
import 'package:kakilima_merchant/features/catalog/data/catalog_repository.dart';
import 'package:kakilima_merchant/features/catalog/domain/catalog_item.dart';
import 'package:kakilima_merchant/features/home/data/session_repository.dart';
import 'package:kakilima_merchant/features/home/domain/home_summary.dart';
import 'package:kakilima_merchant/features/notifications/data/notification_repository.dart';
import 'package:kakilima_merchant/features/notifications/domain/merchant_notification.dart';
import 'package:kakilima_merchant/features/settings/data/settings_repository.dart';
import 'package:kakilima_merchant/features/settings/domain/stall_settings.dart';
import 'package:kakilima_merchant/features/spots/data/spot_repository.dart';
import 'package:kakilima_merchant/features/spots/domain/stall_spot.dart';
import 'package:kakilima_merchant/l10n/gen/app_localizations.dart';
import 'package:kakilima_merchant/features/home/presentation/home_screen.dart'
    show greeting;
import 'package:material_ui/material_ui.dart' show Locale;

ScheduleRow row(Set<int> days, String start, String end) => ScheduleRow(
  days: days,
  start: KlTime.tryParse(start)!,
  end: KlTime.tryParse(end)!,
);

void main() {
  group('jadwal (AT2-13, KPT-142)', () {
    test('lewat tengah malam', () {
      expect(row({6}, '18:00', '02:00').crossesMidnight, isTrue);
      expect(row({6}, '16:00', '21:00').crossesMidnight, isFalse);
      expect(row({6}, '16:00', '16:00').zeroLength, isTrue);
    });

    test('bertumpuk di hari yang sama', () {
      expect(
        findScheduleOverlapDay([
          row({1, 2, 3, 4, 5}, '16:00', '21:00'),
          row({5}, '20:00', '23:00'),
        ]),
        5,
      );
      expect(
        findScheduleOverlapDay([
          row({1, 2, 3, 4, 5}, '06:00', '10:00'),
          row({1, 2, 3, 4, 5}, '16:00', '21:00'),
        ]),
        isNull,
      );
    });

    test('lewat tengah malam bertumpuk dengan pagi hari berikutnya', () {
      expect(
        findScheduleOverlapDay([
          row({6}, '18:00', '02:00'),
          row({7}, '01:00', '05:00'),
        ]),
        7,
      );
      // Minggu malam → Senin pagi (putaran minggu).
      expect(
        findScheduleOverlapDay([
          row({7}, '22:00', '03:00'),
          row({1}, '02:00', '06:00'),
        ]),
        1,
      );
    });
  });

  group('katalog palsu (E40–E45)', () {
    late FakeLapakStore store;
    late FakeCatalogRepository repo;
    setUp(() {
      store = FakeLapakStore(latency: Duration.zero);
      repo = FakeCatalogRepository(store);
    });

    test('ringkasan sesuai mockup: 5 tersedia, 1 habis, 1 tanpa foto', () async {
      final c = await repo.list();
      expect(c.items, isNotEmpty);
      expect(c.unavailable, 1);
      expect(c.withoutPhoto, 1);
      expect(c.hiddenByAdmin, 1);
    });

    test('tambah cukup nama + harga, masuk paling atas', () async {
      final p = await repo.create(
        const CatalogDraft(name: 'Tahu bakso', price: 3000),
      );
      final c = await repo.list();
      expect(c.items.first.id, p.id);
      expect(p.hasPhoto, isFalse);
      expect(p.isAvailable, isTrue);
    });

    test('nama & harga divalidasi', () async {
      await expectLater(
        repo.create(const CatalogDraft(name: 'B', price: 50)),
        throwsA(
          isA<KlApiException>().having(
            (e) => e.kind,
            'kind',
            KlErrorKind.validation,
          ),
        ),
      );
    });

    test('stok dihitung 0 → tidak bisa Tersedia; isi stok → Tersedia', () async {
      final es = (await repo.list()).items.firstWhere(
        (p) => p.trackStock && (p.stockQty ?? 0) == 0,
      );
      await expectLater(
        repo.setAvailability(es.id, available: true),
        throwsA(isA<KlApiException>()),
      );
      final saved = await repo.update(
        es.id,
        CatalogDraft(
          name: es.name,
          price: es.price,
          trackStock: true,
          stockQty: 20,
        ),
      );
      expect(saved.isAvailable, isTrue);
      expect(saved.stockQty, 20);
    });

    test('urutan wajib memuat semua id', () async {
      final ids = (await repo.list()).items.map((p) => p.id).toList();
      final c = await repo.reorder(ids.reversed.toList());
      expect(c.items.first.id, ids.last);
      await expectLater(
        repo.reorder(ids.sublist(1)),
        throwsA(isA<KlApiException>()),
      );
    });
  });

  group('tempat mangkal palsu (E46–E50)', () {
    test('dalam 150 m memakai tempat lama (AT2-11)', () async {
      final store = FakeLapakStore(latency: Duration.zero);
      final repo = FakeSpotRepository(store);
      final before = (await repo.list()).items.length;
      final r = await repo.create(lat: -6.8903, lng: 107.5931);
      expect(r.reusedExisting, isTrue);
      expect((await repo.list()).items.length, before);
    });

    test('jadwal bertumpuk ditolak', () async {
      final store = FakeLapakStore(latency: Duration.zero);
      final repo = FakeSpotRepository(store);
      final spot = (await repo.list()).items.first;
      await expectLater(
        repo.replaceSchedules(spot.id, [
          row({5}, '16:00', '21:00'),
          row({5}, '20:00', '23:00'),
        ]),
        throwsA(isA<KlApiException>()),
      );
    });
  });

  group('sesi palsu (E21–E29)', () {
    test('Mulai di tempat tersimpan → Mangkal; jauh → Keliling sementara + '
        'Jualan di sini? (KPT-140)', () async {
      final near = FakeLapakStore(latency: Duration.zero);
      final r1 = await FakeSessionRepository(
        near,
      ).start(const GeoPosition(-6.8902, 107.593));
      expect(r1.session.mode, SaleMode.mangkal);
      expect(r1.askJualanDiSini, isFalse);

      final far = FakeLapakStore(latency: Duration.zero);
      final r2 = await FakeSessionRepository(
        far,
      ).start(const GeoPosition(-6.95, 107.70));
      expect(r2.session.mode, SaleMode.keliling);
      expect(r2.askJualanDiSini, isTrue);
    });

    test('Berhenti → Beranda kembali tidak berjualan', () async {
      final store = FakeLapakStore(latency: Duration.zero);
      final repo = FakeSessionRepository(store);
      await repo.start(const GeoPosition(-6.8902, 107.593));
      await repo.stop();
      expect((await repo.home()).session, isNull);
    });
  });

  group('pengaturan palsu (E51)', () {
    test('ongkir di atas Rp50.000 ditolak', () async {
      final repo = FakeSettingsRepository(FakeLapakStore(latency: Duration.zero));
      await expectLater(
        repo.patch(const SettingsPatch(deliveryFee: 60000)),
        throwsA(isA<KlApiException>()),
      );
      final s = await repo.patch(const SettingsPatch.radius(3));
      expect(s.effectiveRadiusKm, 3);
    });
  });

  test('"Masih berjualan?" tidak masuk kotak Notifikasi (KPT-170)', () {
    final now = DateTime.now();
    final list = listable([
      MerchantNotification(
        id: 'a',
        kind: NotificationKinds.sessionEndingSoon,
        title: '',
        body: '',
        screen: 'SELLER_HOME',
        createdAt: now,
      ),
      MerchantNotification(
        id: 'b',
        kind: NotificationKinds.productHidden,
        title: '',
        body: '',
        screen: 'SELLER_PRODUCTS',
        createdAt: now,
      ),
    ]);
    expect(list.map((n) => n.id), ['b']);
  });

  test('sapaan mengikuti jam', () {
    final l10n = lookupAppLocalizations(const Locale('id'));
    expect(
      greeting(l10n, 'Darto', DateTime(2027, 1, 2, 7)),
      'Selamat pagi, Darto',
    );
    expect(
      greeting(l10n, 'Darto', DateTime(2027, 1, 2, 16)),
      'Selamat sore, Darto',
    );
    expect(
      greeting(l10n, 'Darto', DateTime(2027, 1, 2, 20)),
      'Selamat malam, Darto',
    );
  });
}
