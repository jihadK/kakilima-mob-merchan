import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../common/widgets/lapak_image.dart';
import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/session_actions.dart';
import '../../location/data/location_service.dart';
import '../domain/stall_spot.dart';
import 'spots_controller.dart';

/// H25 Tempat mangkal saya (E46/E47).
class SpotsScreen extends ConsumerStatefulWidget {
  const SpotsScreen({super.key});

  @override
  ConsumerState<SpotsScreen> createState() => _SpotsScreenState();
}

class _SpotsScreenState extends ConsumerState<SpotsScreen> {
  bool _locating = false;

  Future<void> _addFromHere() async {
    final l10n = AppLocalizations.of(context);
    final loc = ref.read(locationServiceProvider);
    if (!await SessionActions(context, ref).ensureWhenInUse()) return;
    if (!mounted) return;
    if (!await loc.serviceEnabled()) {
      if (!mounted) return;
      final go = await showKlConfirmDialog(
        context,
        title: l10n.gpsOffTitle,
        body: l10n.gpsOffBody,
        confirmLabel: l10n.locGpsOn,
        tone: KlConfirmTone.primary,
      );
      if (go) await loc.openLocationSettings();
      return;
    }
    setState(() => _locating = true);
    final pos = await loc.current();
    final address = pos == null ? null : await loc.addressOf(pos);
    if (!mounted) return;
    setState(() => _locating = false);
    if (pos == null) {
      showKlToast(context, l10n.positionUnavailable);
      return;
    }
    final answer = await showKlSheet<_SaveAnswer>(
      context,
      builder: (_) => _SaveSpotSheet(
        address: address,
        suggestedName: address?.split(',').first.trim(),
      ),
    );
    if (answer == null || !mounted) return;
    try {
      final saved = await ref
          .read(spotsControllerProvider.notifier)
          .create(
            lat: pos.lat,
            lng: pos.lng,
            name: answer.name,
            address: address,
            landmark: answer.landmark,
            photoPath: answer.photoPath,
          );
      if (!mounted) return;
      showKlToast(
        context,
        saved.reusedExisting
            ? l10n.toastSpotReused(saved.spot.name)
            : l10n.toastSpotSaved(saved.spot.name),
        icon: Icons.check_rounded,
      );
      final removed = saved.autoRemoved;
      if (removed != null) {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        if (mounted) showKlToast(context, l10n.toastSpotRemoved(removed.name));
      }
    } on KlApiException catch (e) {
      if (!mounted) return;
      if (e.hasCode(ErrorCode.BATAS_TERCAPAI)) {
        final max = ref.read(spotsControllerProvider).data?.max ?? 10;
        await showKlConfirmDialog(
          context,
          title: l10n.spotsLimitTitle(max),
          body: l10n.spotsFullBlocked(max),
          confirmLabel: l10n.understood,
          tone: KlConfirmTone.primary,
        );
      } else {
        showKlToast(
          context,
          e.isOffline ? KlLocalizations.of(context).needsInternet : e.message,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final st = ref.watch(spotsControllerProvider);
    final list = st.data;
    final online = ref.watch(klOnlineProvider);
    final blocked = list != null && list.full && list.replaceCandidate == null;

    Widget content;
    if (st.firstLoad) {
      content = ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          KlSkeleton(height: 110, radius: 20),
          SizedBox(height: 12),
          KlSkeleton(height: 110, radius: 20),
        ],
      );
    } else if (st.firstError || list == null) {
      content = ListView(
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
              onPressed: ref.read(spotsControllerProvider.notifier).load,
            ),
          ),
        ],
      );
    } else if (list.items.isEmpty) {
      content = ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(child: KlCartIllustration(width: 200)),
          const SizedBox(height: 16),
          Text(
            l10n.spotsEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(l10n.spotsEmptyBody, textAlign: TextAlign.center),
        ],
      );
    } else {
      final candidate = list.replaceCandidate;
      content = RefreshIndicator(
        onRefresh: ref.read(spotsControllerProvider.notifier).load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(l10n.spotsLead, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            if (list.full && candidate != null) ...[
              KlBanner(
                tone: KlBannerTone.warn,
                icon: Icons.swap_horiz_rounded,
                body: l10n.spotsFullReplace(list.max, candidate.name),
              ),
              const SizedBox(height: 12),
            ],
            if (blocked) ...[
              KlBanner(
                tone: KlBannerTone.danger,
                icon: Icons.block_rounded,
                body: l10n.spotsFullBlocked(list.max),
              ),
              const SizedBox(height: 12),
            ],
            for (final s in list.sorted)
              _SpotCard(
                key: ValueKey('spot-${s.id}'),
                spot: s,
                willBeReplaced: list.full && candidate?.id == s.id,
                onTap: () => context.push(AppRoutes.spotEdit(s.id)),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MerchantOfflineBar(text: l10n.offlineChanges),
            MerchantHeader(
              title: l10n.spotsTitle,
              subtitle: list == null
                  ? null
                  : l10n.spotsCount(list.items.length, list.max),
              onBack: () => context.pop(),
            ),
            Expanded(child: content),
          ],
        ),
      ),
      bottomNavigationBar: list == null
          ? null
          : BottomActionBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KlBigButton(
                    key: const Key('add-spot'),
                    label: _locating
                        ? l10n.searchingLocation
                        : l10n.addFromHere,
                    icon: Icons.add_location_alt_outlined,
                    loading: _locating,
                    onPressed: blocked || !online ? null : _addFromHere,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    !online
                        ? KlLocalizations.of(context).needsInternet
                        : l10n.addFromHereHelp,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
    );
  }
}

class _SpotCard extends StatelessWidget {
  const _SpotCard({
    super.key,
    required this.spot,
    required this.willBeReplaced,
    required this.onTap,
  });

  final StallSpot spot;
  final bool willBeReplaced;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final s = spot;
    final meta = [
      if (s.landmark != null) l10n.spotLandmark(s.landmark!),
      ?s.areaLabel,
    ].join(' · ');
    final card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(KlRadius.lg),
        border: willBeReplaced
            ? null
            : Border.all(
                color: s.isCurrent
                    ? KlColors.of(context).success
                    : theme.colorScheme.outlineVariant,
                width: s.isCurrent ? 2 : 1,
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox.square(
            dimension: 56,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(KlRadius.md),
              child: LapakImage(
                url: s.photoUrl,
                fallback: const NoPhotoBox(icon: Icons.storefront_outlined),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.name, style: theme.textTheme.titleMedium),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        s.scheduleLabel ??
                            (s.schedules.isEmpty
                                ? l10n.noSchedule
                                : s.schedules
                                      .map(
                                        (r) => l10n.scheduleSummary(
                                          klDaysLabel(
                                            KlLocalizations.of(context),
                                            r.days,
                                          ),
                                          r.start.label,
                                          r.end.label,
                                        ),
                                      )
                                      .join('; ')),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (s.isCurrent)
                      KlTag(
                        label: l10n.inUse,
                        tone: KlTagTone.success,
                        icon: Icons.circle,
                      ),
                    if (s.isPrimary)
                      KlTag(
                        label: l10n.primaryTag,
                        tone: KlTagTone.primary,
                        icon: Icons.star_rounded,
                      ),
                    if (s.updatedByAdmin) const KlAdminTag(),
                    if (willBeReplaced) KlTag(label: l10n.willBeReplaced),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(KlRadius.lg),
        onTap: onTap,
        child: willBeReplaced
            ? CustomPaint(
                foregroundPainter: DashedBorderPainter(
                  color: theme.colorScheme.outline,
                  radius: KlRadius.lg,
                ),
                child: card,
              )
            : card,
      ),
    );
  }
}

class _SaveAnswer {
  const _SaveAnswer({this.name, this.landmark, this.photoPath});

  final String? name;
  final String? landmark;
  final String? photoPath;
}

/// Lembar "Simpan tempat ini?" (AT2-10c).
class _SaveSpotSheet extends ConsumerStatefulWidget {
  const _SaveSpotSheet({this.address, this.suggestedName});

  final String? address;
  final String? suggestedName;

  @override
  ConsumerState<_SaveSpotSheet> createState() => _SaveSpotSheetState();
}

class _SaveSpotSheetState extends ConsumerState<_SaveSpotSheet> {
  late final _name = TextEditingController(text: widget.suggestedName ?? '');
  final _landmark = TextEditingController();
  String? _photo;

  @override
  void dispose() {
    _name.dispose();
    _landmark.dispose();
    super.dispose();
  }

  String? _trim(String s) => s.trim().isEmpty ? null : s.trim();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.saveSpotTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.location_on_rounded, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(widget.address ?? l10n.addressUnknown)),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _name,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: '${l10n.placeNameLabel} ${l10n.optional}',
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        KlMoreFields(
          summary: l10n.mangkalMoreSummary,
          children: [
            TextField(
              controller: _landmark,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: l10n.landmarkLabel,
                hintText: l10n.landmarkHint,
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.spotPhotoLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (_photo != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(KlRadius.md),
                  child: SizedBox(
                    height: 120,
                    child: LapakImage(
                      url: _photo,
                      fallback: const NoPhotoBox(),
                    ),
                  ),
                ),
              ),
            KlPhotoButtons(
              primaryCamera: false,
              onPick: (s) async {
                final r = await ref.read(klPhotoPickerProvider).pick(s);
                if (r is KlPickedPhoto && mounted) {
                  setState(() => _photo = r.path);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 18),
        KlBigButton(
          key: const Key('save-spot'),
          label: l10n.saveSpot,
          icon: Icons.check_rounded,
          onPressed: () => Navigator.pop(
            context,
            _SaveAnswer(
              name: _trim(_name.text),
              landmark: _trim(_landmark.text),
              photoPath: _photo,
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: Text(KlLocalizations.of(context).cancel),
        ),
      ],
    );
  }
}
