import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/dev_flags.dart';
import '../../../app/routes.dart';
import '../../../common/admin_contact.dart';
import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../spots/presentation/spots_controller.dart';
import '../data/profile_repository.dart';

/// H11 Akun: kartu Lapak mendapat baris Pengaturan Lapak (H24) dan Tempat
/// mangkal saya (H25).
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final flags = ref.watch(merchantDevFlagsProvider);
    final profile = ref.watch(merchantProfileProvider);
    final p = profile.value;
    final spots = ref.watch(spotsControllerProvider).data;

    Widget row({
      required IconData icon,
      required String title,
      String? subtitle,
      VoidCallback? onTap,
      Color? color,
      Key? key,
    }) => ListTile(
      key: key,
      minTileHeight: 72,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18),
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MerchantHeader(title: l10n.accountTitle, big: true),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(merchantProfileProvider.future),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    if (flags.demo) ...[
                      KlBanner(
                        tone: KlBannerTone.info,
                        icon: Icons.science_outlined,
                        body: l10n.demoBanner,
                      ),
                      const SizedBox(height: 12),
                    ],
                    LapakCard(
                      child: p == null
                          ? profile.hasError
                                ? KlStateMessage(
                                    icon: Icons.error_outline_rounded,
                                    title: l10n.loadFailed,
                                    action: TextButton(
                                      onPressed: () => ref.invalidate(
                                        merchantProfileProvider,
                                      ),
                                      child: Text(
                                        KlLocalizations.of(context).retry,
                                      ),
                                    ),
                                  )
                                : const KlSkeleton(height: 56)
                          : Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor:
                                      theme.colorScheme.primaryContainer,
                                  child: Text(
                                    p.initials,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: theme.colorScheme.primary,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.name,
                                        style: theme.textTheme.titleLarge,
                                      ),
                                      Text(
                                        p.phoneLabel,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    ),
                    section(l10n.stallSection),
                    LapakCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          if (p != null)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.businessName,
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        Text(
                                          '${p.categoryName} · ${p.sellerTypeLabel}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (p.verified)
                                    KlTag(
                                      label: p.verificationLabel ?? '',
                                      tone: KlTagTone.success,
                                      icon: Icons.verified_rounded,
                                    ),
                                ],
                              ),
                            ),
                          const Divider(height: 1),
                          row(
                            key: const Key('row-settings'),
                            icon: Icons.tune_rounded,
                            title: l10n.settingsTitle,
                            subtitle: l10n.settingsRowSub,
                            onTap: () => context.push(AppRoutes.settings),
                          ),
                          const Divider(height: 1),
                          row(
                            key: const Key('row-spots'),
                            icon: Icons.storefront_outlined,
                            title: l10n.spotsTitle,
                            subtitle: spots == null
                                ? null
                                : l10n.spotsRowCount(spots.items.length),
                            onTap: () => context.push(AppRoutes.spots),
                          ),
                        ],
                      ),
                    ),
                    section(l10n.otherSection),
                    LapakCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          row(
                            icon: Icons.support_agent_rounded,
                            title: l10n.help,
                            subtitle: l10n.helpSub,
                            onTap: () {
                              final who = adminMessageIdentity(ref);
                              openAdminWhatsApp(
                                context,
                                ref,
                                title: l10n.waTitleHelp,
                                message: l10n.waHelp(who.name, who.business),
                              );
                            },
                          ),
                          if (flags.locationProto) ...[
                            const Divider(height: 1),
                            row(
                              icon: Icons.bug_report_outlined,
                              title: l10n.devLogRow,
                              subtitle: l10n.devLogRowSub,
                              onTap: () => context.push(AppRoutes.protoLog),
                            ),
                          ],
                          const Divider(height: 1),
                          row(
                            icon: Icons.logout_rounded,
                            title: l10n.logout,
                            color: theme.colorScheme.error,
                            onTap: () =>
                                showKlToast(context, l10n.logoutUnavailable),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
