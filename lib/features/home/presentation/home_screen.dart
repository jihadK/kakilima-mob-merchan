import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../common/admin_contact.dart';
import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/data/profile_repository.dart';
import '../domain/home_summary.dart';
import 'home_controller.dart';
import 'session_card.dart';

/// H07 Beranda: hero + kartu sesi (02b) + baris Dagangan (02a).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // Kembali ke app: periksa GPS/izin (H27) dan muat ulang E21.
    _life = AppLifecycleListener(
      onResume: () => ref.read(homeControllerProvider.notifier).load(),
    );
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(homeControllerProvider);
    final c = ref.read(homeControllerProvider.notifier);
    final home = st.home;
    final selling = home?.session != null;

    final Widget body;
    if (st.load.firstError) {
      body = Padding(
        padding: const EdgeInsets.all(20),
        child: KlStateMessage(
          icon: st.load.isOffline
              ? Icons.wifi_off_rounded
              : Icons.error_outline_rounded,
          title: l10n.loadFailed,
          body: l10n.loadFailedBody,
          tone: KlBannerTone.warn,
          action: KlBigButton(
            label: KlLocalizations.of(context).retry,
            icon: Icons.refresh_rounded,
            onPressed: c.load,
          ),
        ),
      );
    } else {
      final end = home?.lastEnd;
      body = Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (home != null &&
                end != null &&
                home.session == null &&
                !st.endedDismissed) ...[
              _EndedCard(end: end, onClose: c.dismissEnded),
              const SizedBox(height: 12),
            ],
            if (home == null)
              const LapakCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KlSkeleton(height: 24, widthFactor: 0.5),
                    SizedBox(height: 10),
                    KlSkeleton(height: 16, widthFactor: 0.8),
                    SizedBox(height: 16),
                    KlSkeleton(height: 72, radius: 20),
                  ],
                ),
              )
            else
              const SessionCard(),
            const SizedBox(height: 12),
            _CatalogRow(summary: home?.products),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          MerchantOfflineBar(
            text: selling ? l10n.offlineLocation : l10n.offlineChanges,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: c.load,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _Hero(state: home?.state ?? SellingState.offline),
                  body,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String greeting(AppLocalizations l10n, String name, DateTime now) {
  final h = now.hour;
  if (h >= 4 && h < 11) return l10n.greetMorning(name);
  if (h >= 11 && h < 15) return l10n.greetNoon(name);
  if (h >= 15 && h < 18) return l10n.greetAfternoon(name);
  return l10n.greetEvening(name);
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.state});

  final SellingState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(merchantProfileProvider).value;
    final (label, tone) = switch (state) {
      SellingState.selling => (l10n.statusSelling, KlStatusTone.hijau),
      SellingState.resting => (l10n.statusResting, KlStatusTone.kuning),
      SellingState.offline => (l10n.statusOffline, KlStatusTone.abu),
    };
    return KlHeroBackground(
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (profile != null)
                      Text(
                        greeting(l10n, profile.name, DateTime.now()),
                        style: theme.textTheme.bodyMedium,
                      )
                    else
                      const KlSkeleton(height: 16, width: 160),
                    const SizedBox(height: 4),
                    if (profile != null)
                      Semantics(
                        header: true,
                        child: Text(
                          profile.businessName,
                          style: theme.textTheme.headlineSmall,
                        ),
                      )
                    else
                      const KlSkeleton(height: 28, width: 200),
                    const SizedBox(height: 10),
                    KlStatusBadge(
                      label: label,
                      tone: tone,
                      pulse: state == SellingState.selling,
                    ),
                  ],
                ),
              ),
              const KlCartIllustration(width: 120),
            ],
          ),
        ),
      ),
    );
  }
}

/// H28 kartu sesi berakhir (bisa ditutup ×).
class _EndedCard extends ConsumerWidget {
  const _EndedCard({required this.end, required this.onClose});

  final SessionEnd end;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    final admin = end.reason == EndReason.admin;
    final body = switch (end.reason) {
      EndReason.noLocation =>
        end.lastLocationAt == null
            ? l10n.endedNoLocationPlain
            : l10n.endedNoLocation(klFormatClock(end.lastLocationAt!)),
      EndReason.scheduleOver => l10n.endedSchedule(
        end.spotName ?? '-',
        klFormatClock(end.endedAt),
      ),
      EndReason.mangkalMax => l10n.endedMangkalMax,
      EndReason.admin => l10n.endedAdminBody,
      EndReason.other => end.text,
    };
    return Container(
      key: const Key('ended-card'),
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 14),
      decoration: BoxDecoration(
        color: kl.surface2,
        borderRadius: BorderRadius.circular(KlRadius.xl),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Icon(
              admin ? Icons.power_settings_new_rounded : Icons.schedule_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  admin ? l10n.endedAdminTitle : l10n.endedAutoTitle,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(body, style: theme.textTheme.bodyMedium),
                if (admin)
                  TextButton.icon(
                    onPressed: () {
                      final who = adminMessageIdentity(ref);
                      openAdminWhatsApp(
                        context,
                        ref,
                        title: l10n.chatAdmin,
                        message: l10n.waHelp(who.name, who.business),
                      );
                    },
                    icon: const Icon(Icons.chat_outlined),
                    label: Text(l10n.chatAdmin),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded),
            tooltip: KlLocalizations.of(context).close,
          ),
        ],
      ),
    );
  }
}

/// Baris Dagangan H07 (E21 `products_summary`).
class _CatalogRow extends StatelessWidget {
  const _CatalogRow({required this.summary});

  final CatalogSummary? summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    final s = summary;
    final icon = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(KlRadius.md),
      ),
      child: Icon(Icons.rice_bowl_rounded, color: theme.colorScheme.primary),
    );
    if (s == null) {
      return const LapakCard(
        child: Row(
          children: [
            KlSkeleton(height: 48, width: 48, radius: 14),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KlSkeleton(height: 18, width: 100),
                  SizedBox(height: 8),
                  KlSkeleton(height: 14, width: 150),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final empty = s.total == 0;
    return LapakCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  empty ? l10n.catalogEmptyTitle : l10n.catalogTitle,
                  style: theme.textTheme.titleMedium,
                ),
                if (empty)
                  Text(l10n.catalogEmptyHome, style: theme.textTheme.bodySmall)
                else
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: l10n.catalogAvailable(s.available),
                          style: TextStyle(
                            color: kl.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: l10n.catalogUnavailablePart(s.unavailable),
                        ),
                      ],
                    ),
                    style: theme.textTheme.bodyMedium,
                  ),
                if (!empty && s.hiddenByAdmin > 0)
                  Text(
                    l10n.catalogHidden(s.hiddenByAdmin),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (!empty && s.withoutPhoto > 0)
                  Text(
                    l10n.catalogNoPhoto(s.withoutPhoto),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: kl.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            key: const Key('catalog-row-action'),
            onPressed: () => empty
                ? context.push(AppRoutes.productNew)
                : context.go(AppRoutes.catalog),
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            child: Text(empty ? l10n.add : l10n.edit),
          ),
        ],
      ),
    );
  }
}
