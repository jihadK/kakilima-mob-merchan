import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/data_source.dart';
import '../../../common/fake/fake_lapak_store.dart';
import '../domain/merchant_notification.dart';

/// Kotak Notifikasi (PLAN-01 E13–E15).
abstract interface class NotificationRepository {
  Future<List<MerchantNotification>> list();
  Future<void> markRead(String id);
}

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => ref.watch(useFakeSellerDataProvider)
      ? FakeNotificationRepository(ref.watch(fakeLapakStoreProvider))
      : ApiNotificationRepository(ref.watch(klApiProvider)),
);

/// `SESI_AKAN_BERAKHIR` tidak ditampilkan di kotak (KPT-170).
List<MerchantNotification> listable(Iterable<MerchantNotification> all) => [
  for (final n in all)
    if (n.kind != NotificationKinds.sessionEndingSoon) n,
];

class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._api);

  final KakilimaApi _api;

  @override
  Future<List<MerchantNotification>> list() => guardApi(() async {
    final r = (await _api.getNotifikasiApi().listNotifications()).data!;
    return listable(
      r.data.map(
        (n) => MerchantNotification(
          id: n.id,
          kind: n.kind,
          title: n.title,
          body: n.body,
          screen: n.target.screen,
          targetId: n.target.id,
          createdAt: n.createdAt,
          readAt: n.readAt,
        ),
      ),
    );
  });

  @override
  Future<void> markRead(String id) =>
      guardApi(() => _api.getNotifikasiApi().markNotificationRead(id: id));
}

class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository(this._s);

  final FakeLapakStore _s;

  @override
  Future<List<MerchantNotification>> list() async {
    await _s.delay();
    return listable(_s.notifications);
  }

  @override
  Future<void> markRead(String id) async {
    final i = _s.notifications.indexWhere((n) => n.id == id);
    if (i >= 0 && _s.notifications[i].unread) {
      _s.notifications[i] = _s.notifications[i].markRead(DateTime.now());
    }
  }
}
