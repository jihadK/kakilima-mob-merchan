import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/merchant_notification.dart';
import 'notifications_controller.dart';

/// Layar tujuan notifikasi. Nilai `target.screen` PLAN-02 belum ada di spec
/// (dilaporkan ke kl-api); sementara memakai nama ini.
abstract final class MerchantTargets {
  static const products = 'SELLER_PRODUCTS';
  static const home = 'SELLER_HOME';
  static const spots = 'SELLER_SPOTS';
  static const settings = 'SELLER_SETTINGS';
}

/// H10 Notifikasi (jenis baru PLAN-02).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(notificationsControllerProvider);
    final c = ref.read(notificationsControllerProvider.notifier);
    final list = st.data;

    Widget body;
    if (st.firstLoad) {
      body = ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          KlSkeleton(height: 84, radius: 20),
          SizedBox(height: 10),
          KlSkeleton(height: 84, radius: 20),
          SizedBox(height: 10),
          KlSkeleton(height: 84, radius: 20),
        ],
      );
    } else if (st.firstError || list == null) {
      body = ListView(
        padding: const EdgeInsets.all(20),
        children: [
          KlStateMessage(
            icon: st.isOffline
                ? Icons.wifi_off_rounded
                : Icons.error_outline_rounded,
            tone: KlBannerTone.warn,
            title: l10n.loadFailed,
            body: l10n.loadFailedBody,
            action: KlBigButton(
              label: KlLocalizations.of(context).retry,
              icon: Icons.refresh_rounded,
              onPressed: c.load,
            ),
          ),
        ],
      );
    } else if (list.isEmpty) {
      body = ListView(
        padding: const EdgeInsets.all(20),
        children: [
          KlStateMessage(
            icon: Icons.notifications_none_rounded,
            title: l10n.notifEmptyTitle,
            body: l10n.notifEmptyBody,
          ),
        ],
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final n = list[i];
          return _NotificationTile(
            item: n,
            onTap: () {
              c.markRead(n);
              switch (n.screen) {
                case MerchantTargets.products:
                  context.go(AppRoutes.catalog);
                case MerchantTargets.spots:
                  context.push(AppRoutes.spots);
                case MerchantTargets.settings:
                  context.push(AppRoutes.settings);
                default:
                  context.go(AppRoutes.home);
              }
            },
          );
        },
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MerchantOfflineBar(text: l10n.offlineChanges),
            MerchantHeader(title: l10n.notifTitle, big: true),
            Expanded(
              child: RefreshIndicator(onRefresh: c.load, child: body),
            ),
          ],
        ),
      ),
    );
  }
}

String notificationTime(
  AppLocalizations l10n,
  KlLocalizations core,
  DateTime at,
  DateTime now,
) {
  final t = at.toLocal();
  final clock = klFormatClock(t);
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return clock;
  if (diff == 1) return l10n.notifYesterday(clock);
  return '${klDayLong(core, t.weekday)} $clock';
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final MerchantNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = KlLocalizations.of(context);
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    final n = item;
    final (icon, color) = switch (n.kind) {
      NotificationKinds.productHidden => (
        Icons.visibility_off_rounded,
        theme.colorScheme.error,
      ),
      NotificationKinds.updatedByAdmin => (
        Icons.admin_panel_settings_outlined,
        kl.info,
      ),
      NotificationKinds.sessionStoppedByAdmin => (
        Icons.power_settings_new_rounded,
        theme.colorScheme.onSurfaceVariant,
      ),
      _ => (Icons.schedule_rounded, theme.colorScheme.onSurfaceVariant),
    };
    final area = switch (n.screen) {
      MerchantTargets.products => l10n.areaCatalog,
      MerchantTargets.spots => l10n.areaSpots,
      MerchantTargets.settings => l10n.areaSettings,
      _ => l10n.areaHome,
    };
    return Semantics(
      label: n.unread ? l10n.unreadSemantic : null,
      child: Material(
        color: n.unread
            ? theme.colorScheme.primaryContainer.withAlpha(110)
            : theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(KlRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(KlRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withAlpha(28),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: n.unread ? FontWeight.w800 : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(n.body, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Text(
                        '${notificationTime(l10n, core, n.createdAt, DateTime.now())} · $area',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (n.unread)
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
