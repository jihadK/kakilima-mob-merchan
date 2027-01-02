import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../common/admin_contact.dart';
import '../../../common/widgets/lapak_image.dart';
import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../location/data/location_service.dart';
import '../../spots/presentation/spots_controller.dart';
import '../domain/stall_settings.dart';
import 'settings_controller.dart';

/// Status izin lokasi latar untuk baris "Pemberitahuan pindah tempat".
final _backgroundGrantedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(locationServiceProvider).backgroundGranted(),
);

String kmLabel(double km) => km == km.roundToDouble()
    ? km.toInt().toString()
    : km.toString().replaceAll('.', ',');

/// H24 Pengaturan Lapak: setiap sakelar/chip tersimpan seketika (E51).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    SettingsPatch p,
  ) async {
    final l10n = AppLocalizations.of(context);
    final c = ref.read(settingsControllerProvider.notifier);
    final r = await c.patch(p);
    if (!context.mounted) return;
    switch (r) {
      case SaveOutcome.saved:
        showKlToast(
          context,
          c.lastTurnedOffDeliveryNow
              ? l10n.toastDeliveryOffSelling
              : l10n.saved,
          icon: Icons.check_rounded,
        );
      case SaveOutcome.queued:
        showKlToast(context, l10n.toastQueued);
      case SaveOutcome.rejected:
        showKlToast(context, c.lastError ?? l10n.saveFailed);
    }
  }

  Future<void> _changePhoto(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final picker = ref.read(klPhotoPickerProvider);
    KlPickedPhoto? picked;
    while (true) {
      final source = await showKlSheet<KlPhotoSource>(
        context,
        builder: (ctx) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.stallPhotoSheetTitle,
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(l10n.stallPhotoSheetLead),
            const SizedBox(height: 16),
            KlPhotoButtons(
              longGalleryLabel: true,
              onPick: (s) => Navigator.pop(ctx, s),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(KlLocalizations.of(ctx).cancel),
            ),
          ],
        ),
      );
      if (source == null || !context.mounted) return;
      final r = await picker.pick(source);
      if (!context.mounted) return;
      if (r is KlPhotoDenied) {
        showKlToast(
          context,
          r.source == KlPhotoSource.camera
              ? KlLocalizations.of(context).photoCameraDeniedBody
              : KlLocalizations.of(context).photoGalleryDeniedBody,
        );
        return;
      }
      if (r is! KlPickedPhoto) return;
      // Pratinjau: Pakai Foto Ini / Pilih foto lain.
      final use = await showKlSheet<bool>(
        context,
        builder: (ctx) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(KlRadius.lg),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: LapakImage(url: r.path, fallback: const NoPhotoBox()),
              ),
            ),
            const SizedBox(height: 16),
            KlBigButton(
              label: l10n.usePhoto,
              icon: Icons.check_rounded,
              onPressed: () => Navigator.pop(ctx, true),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(l10n.pickAnother),
            ),
          ],
        ),
      );
      if (!context.mounted || use == null) return;
      if (use) {
        picked = r;
        break;
      }
    }
    final err = await ref
        .read(settingsControllerProvider.notifier)
        .replacePhoto(picked.path);
    if (!context.mounted) return;
    showKlToast(
      context,
      err == null
          ? l10n.saved
          : err.isOffline
          ? l10n.photoUploadFailed
          : err.message,
    );
  }

  Future<void> _otherFee(
    BuildContext context,
    WidgetRef ref,
    StallSettings s,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: klMoneyText(s.deliveryFee));
    final v = await showKlSheet<int>(
      context,
      builder: (ctx) => _OtherSheet(
        title: l10n.feeTitle,
        child: KlMoneyField(
          controller: ctrl,
          label: l10n.feeTitle,
          autofocus: true,
          helperText: l10n.feeHelp,
        ),
        onSave: () {
          final n = klParseMoney(ctrl.text) ?? 0;
          Navigator.pop(ctx, n);
        },
      ),
    );
    ctrl.dispose();
    if (v != null && context.mounted) {
      await _save(context, ref, SettingsPatch(deliveryFee: v));
    }
  }

  Future<void> _otherRadius(
    BuildContext context,
    WidgetRef ref,
    StallSettings s,
  ) async {
    final l10n = AppLocalizations.of(context);
    var km = s.effectiveRadiusKm;
    final v = await showKlSheet<double>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => _OtherSheet(
          title: l10n.radiusTitle,
          onSave: () => Navigator.pop(ctx, km),
          child: KlCounter(
            value: km,
            min: SettingsRules.radiusMin,
            max: SettingsRules.radiusMax,
            step: SettingsRules.radiusStep,
            suffix: 'km',
            semanticLabel: l10n.radiusTitle,
            onChanged: (n) => set(() => km = n.toDouble()),
          ),
        ),
      ),
    );
    if (v != null && context.mounted) {
      await _save(context, ref, SettingsPatch.radius(v));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final st = ref.watch(settingsControllerProvider);
    final s = st.settings;
    final spots = ref.watch(spotsControllerProvider).data;
    final bg = ref.watch(_backgroundGrantedProvider).value;
    final online = ref.watch(klOnlineProvider);

    Widget content;
    if (st.load.firstLoad) {
      content = ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          KlSkeleton(height: 200, radius: 28),
          SizedBox(height: 12),
          KlSkeleton(height: 160, radius: 28),
          SizedBox(height: 12),
          KlSkeleton(height: 220, radius: 28),
        ],
      );
    } else if (st.load.firstError || s == null) {
      content = ListView(
        padding: const EdgeInsets.all(20),
        children: [
          KlStateMessage(
            icon: st.load.isOffline
                ? Icons.wifi_off_rounded
                : Icons.error_outline_rounded,
            tone: KlBannerTone.warn,
            title: l10n.loadFailed,
            body: l10n.loadFailedBody,
            action: KlBigButton(
              label: KlLocalizations.of(context).retry,
              icon: Icons.refresh_rounded,
              onPressed: ref.read(settingsControllerProvider.notifier).load,
            ),
          ),
        ],
      );
    } else {
      final fee = s.deliveryFee;
      final feeOther = !SettingsRules.feeChips.contains(fee);
      final radius = s.deliveryRadiusKm;
      final radiusOther =
          radius != null && !SettingsRules.radiusChips.contains(radius);
      final primary = spots?.items.where((x) => x.isPrimary).firstOrNull;
      content = ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          // Foto lapak
          LapakCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.stallPhotoTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(KlRadius.lg),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Semantics(
                      image: true,
                      label: l10n.stallPhotoSemantic(s.businessName),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          LapakImage(
                            url: s.stallPhotoUrl,
                            fallback: Stack(
                              fit: StackFit.expand,
                              children: [
                                const NoPhotoBox(
                                  icon: Icons.storefront_outlined,
                                ),
                                Align(
                                  alignment: const Alignment(0, 0.6),
                                  child: Text(l10n.noStallPhoto),
                                ),
                              ],
                            ),
                          ),
                          if (st.uploading)
                            ColoredBox(
                              color: Colors.black.withAlpha(110),
                              child: Center(
                                child: Text(
                                  KlLocalizations.of(context).photoUploading,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(l10n.stallPhotoHelp, style: theme.textTheme.bodySmall),
                const SizedBox(height: 10),
                SizedBox(
                  height: KlTapSize.button,
                  child: OutlinedButton.icon(
                    key: const Key('stall-photo'),
                    onPressed: !online || st.uploading
                        ? null
                        : () => _changePhoto(context, ref),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(
                      !online
                          ? KlLocalizations.of(context).needsInternet
                          : s.stallPhotoUrl == null
                          ? l10n.addStallPhoto
                          : l10n.changePhoto,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Data lapak (hanya lewat Admin, KPT-138)
          LapakCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.stallDataTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                _LockedRow(
                  label: l10n.businessNameLabel,
                  value: s.businessName,
                ),
                _LockedRow(label: l10n.categoryLabel, value: s.categoryName),
                _LockedRow(
                  label: l10n.sellerTypeLabel,
                  value: s.sellerTypeLabel,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: KlTapSize.button,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final who = adminMessageIdentity(ref);
                      openAdminWhatsApp(
                        context,
                        ref,
                        title: l10n.waTitleChange,
                        lead: l10n.waLeadChange,
                        message: l10n.waChangeData(who.name, who.business),
                      );
                    },
                    icon: const Icon(Icons.chat_outlined),
                    label: Text(l10n.requestChange),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Antar
          LapakCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  key: const Key('delivery-enabled'),
                  contentPadding: EdgeInsets.zero,
                  value: s.deliveryEnabled,
                  onChanged: (v) =>
                      _save(context, ref, SettingsPatch(deliveryEnabled: v)),
                  title: Text(
                    l10n.deliveryTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: Text(l10n.deliveryBody),
                ),
                if (s.deliveryEnabled) ...[
                  const Divider(height: 24),
                  _FieldTitle(
                    text: l10n.feeTitle,
                    pending: st.pending.contains('delivery_fee'),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final f in SettingsRules.feeChips)
                        KlPickChip(
                          label: f == 0 ? l10n.feeFree : formatRupiah(f),
                          selected: fee == f,
                          onTap: () => _save(
                            context,
                            ref,
                            SettingsPatch(deliveryFee: f),
                          ),
                        ),
                      KlPickChip(
                        label: feeOther ? formatRupiah(fee) : l10n.other,
                        selected: feeOther,
                        onTap: () => _otherFee(context, ref, s),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.feeHelp, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 16),
                  _FieldTitle(
                    text: l10n.radiusTitle,
                    pending: st.pending.contains('delivery_radius_km'),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final km in SettingsRules.radiusChips)
                        KlPickChip(
                          label: km == s.deliveryRadiusDefaultKm
                              ? '${l10n.radiusChip(kmLabel(km))} ${l10n.radiusDefault}'
                              : l10n.radiusChip(kmLabel(km)),
                          selected: s.effectiveRadiusKm == km && !radiusOther,
                          onTap: () => _save(
                            context,
                            ref,
                            SettingsPatch.radius(
                              km == s.deliveryRadiusDefaultKm ? null : km,
                            ),
                          ),
                        ),
                      KlPickChip(
                        label: radiusOther
                            ? l10n.radiusChip(kmLabel(radius))
                            : l10n.other,
                        selected: radiusOther,
                        onTap: () => _otherRadius(context, ref, s),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.radiusHelp, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          LapakCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: s.showContact,
              onChanged: (v) =>
                  _save(context, ref, SettingsPatch(showContact: v)),
              title: Text(
                l10n.contactTitle,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(l10n.contactBody),
            ),
          ),
          const SizedBox(height: 12),
          LapakCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  minTileHeight: 72,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(l10n.spotsRowTitle),
                  subtitle: spots == null
                      ? null
                      : Text(
                          primary == null
                              ? l10n.spotsRowCount(spots.items.length)
                              : l10n.spotsRowSub(
                                  spots.items.length,
                                  primary.name,
                                ),
                        ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.spots),
                ),
                const Divider(height: 1),
                ListTile(
                  minTileHeight: 72,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                  leading: const Icon(Icons.share_location_rounded),
                  title: Text(l10n.bgRowTitle),
                  subtitle: bg == null
                      ? null
                      : Text(bg ? l10n.bgOn : l10n.bgOff),
                  trailing: bg == false
                      ? TextButton(
                          onPressed: () async {
                            await context.push<bool>(
                              AppRoutes.backgroundPermission,
                            );
                            ref.invalidate(_backgroundGrantedProvider);
                          },
                          child: Text(l10n.turnOn),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MerchantOfflineBar(text: l10n.offlineChanges),
            MerchantHeader(
              title: l10n.settingsTitle,
              onBack: () => context.pop(),
              trailing: s?.updatedByAdmin ?? false ? const KlAdminTag() : null,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: ref.read(settingsControllerProvider.notifier).load,
                child: content,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldTitle extends StatelessWidget {
  const _FieldTitle({required this.text, required this.pending});

  final String text;
  final bool pending;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
      if (pending) const KlPendingSignal(),
    ],
  );
}

class _LockedRow extends StatelessWidget {
  const _LockedRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value, ${l10n.lockedSemantic}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(value, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
            Icon(
              Icons.lock_outline_rounded,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _OtherSheet extends StatelessWidget {
  const _OtherSheet({
    required this.title,
    required this.child,
    required this.onSave,
  });

  final String title;
  final Widget child;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      child,
      const SizedBox(height: 16),
      KlBigButton(label: KlLocalizations.of(context).save, onPressed: onSave),
      TextButton(
        onPressed: () => Navigator.pop(context),
        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        child: Text(KlLocalizations.of(context).cancel),
      ),
    ],
  );
}
