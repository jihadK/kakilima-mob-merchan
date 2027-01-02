import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../common/load_state.dart';
import '../data/notification_repository.dart';
import '../domain/merchant_notification.dart';

class NotificationsController
    extends Notifier<LoadState<List<MerchantNotification>>> {
  NotificationRepository get _repo => ref.read(notificationRepositoryProvider);

  @override
  LoadState<List<MerchantNotification>> build() {
    Future.microtask(load);
    return const LoadState(loading: true);
  }

  Future<void> load() async {
    state = state.copyWith(loading: true, error: state.error);
    try {
      final list = await _repo.list();
      if (ref.mounted) state = LoadState(data: list);
    } on KlApiException catch (e) {
      if (ref.mounted) state = state.copyWith(loading: false, error: e);
    }
  }

  /// Tandai dibaca seketika; gagal kirim tidak mengganggu (dibaca lagi nanti).
  Future<void> markRead(MerchantNotification n) async {
    if (!n.unread) return;
    final list = state.data;
    if (list != null) {
      state = LoadState(
        data: [
          for (final x in list) x.id == n.id ? x.markRead(DateTime.now()) : x,
        ],
      );
    }
    try {
      await _repo.markRead(n.id);
    } on KlApiException catch (_) {}
  }
}

final notificationsControllerProvider =
    NotifierProvider<
      NotificationsController,
      LoadState<List<MerchantNotification>>
    >(NotificationsController.new);

/// Lencana angka di menu bawah Notifikasi.
final unreadNotificationCountProvider = Provider<int>(
  (ref) =>
      ref
          .watch(notificationsControllerProvider)
          .data
          ?.where((n) => n.unread)
          .length ??
      0,
);
