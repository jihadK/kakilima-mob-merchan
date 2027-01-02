import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../location/data/location_service.dart';
import '../domain/home_summary.dart';
import 'home_controller.dart';
import 'session_actions.dart';

/// Kartu sesi pedagang (DESIGN_SYSTEM §6 v2.2 + v2.4; SPEC H07 02b).
class SessionCard extends ConsumerWidget {
  const SessionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final st = ref.watch(homeControllerProvider);
    final home = st.home!;
    final s = home.session;
    final online = ref.watch(klOnlineProvider);
    final actions = SessionActions(context, ref);
    if (s == null) {
      return _OfflineCard(
        starting: st.starting,
        online: online,
        onStart: actions.start,
      );
    }
    if (s.state == SellingState.resting) {
      return _RestingCard(session: s, actions: actions, queued: st.queued);
    }
    return _SellingCard(
      session: s,
      delivery: home.delivery,
      problem: st.problem,
      online: online,
      busy: st.busy,
      queued: st.queued,
      actions: actions,
    );
  }
}

class _OfflineCard extends StatelessWidget {
  const _OfflineCard({
    required this.starting,
    required this.online,
    required this.onStart,
  });

  final bool starting;
  final bool online;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return LapakCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.sessionOfflineTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(l10n.sessionOfflineBody, style: _meta(context)),
          const SizedBox(height: 16),
          if (starting)
            KlBigButton(
              label: l10n.searchingLocation,
              onPressed: null,
              tone: KlButtonTone.success,
              size: KlButtonSize.xlarge,
              icon: Icons.my_location_rounded,
              semanticLabel: l10n.searchingLocation,
            )
          else
            KlBigButton(
              key: const Key('start-selling'),
              label: l10n.startSelling,
              icon: Icons.play_arrow_rounded,
              tone: KlButtonTone.success,
              size: KlButtonSize.xlarge,
              onPressed: online ? onStart : null,
            ),
          if (starting) ...[
            const SizedBox(height: 10),
            const LinearProgressIndicator(),
          ],
          if (!online) ...[
            const SizedBox(height: 8),
            Text(
              l10n.startNeedsInternet,
              textAlign: TextAlign.center,
              style: _meta(context),
            ),
          ],
        ],
      ),
    );
  }
}

TextStyle? _meta(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: color.withAlpha(90), blurRadius: 6)],
    ),
  );
}

class _SellingCard extends StatelessWidget {
  const _SellingCard({
    required this.session,
    required this.delivery,
    required this.problem,
    required this.online,
    required this.busy,
    required this.queued,
    required this.actions,
  });

  final ActiveSession session;
  final DeliveryInfo delivery;
  final LocationProblem? problem;
  final bool online;
  final bool busy;
  final bool queued;
  final SessionActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    final s = session;
    final keliling = s.mode == SaleMode.keliling;
    final since = l10n.sinceTime(klFormatClock(s.startedAt));
    final fresh = DateTime.now().difference(s.locationAt).inMinutes < 2;
    final sent = !online || queued
        ? KlLocalizations.of(context).pendingSignal
        : fresh
        ? l10n.locationSentJustNow
        : l10n.locationSentAt(klFormatClock(s.locationAt));
    final meta = keliling
        ? '$sent · $since'
        : [
            l10n.mangkalMeta,
            if (s.scheduleEndLabel != null)
              l10n.scheduleUntil(s.scheduleEndLabel!),
          ].join(' · ');

    // Satu peringatan saja: H27 menggantikan baris kuning (SPEC H27).
    Widget? warning;
    if (problem == LocationProblem.gpsOff) {
      warning = _ProblemBar(
        icon: Icons.location_disabled_rounded,
        text: l10n.locGpsOff,
        action: l10n.locGpsOn,
        onTap: () =>
            actions.ref.read(locationServiceProvider).openLocationSettings(),
      );
    } else if (problem == LocationProblem.permissionRevoked) {
      warning = _ProblemBar(
        icon: Icons.location_off_rounded,
        text: l10n.locDenied,
        action: l10n.locAllowAgain,
        onTap: () async {
          final loc = actions.ref.read(locationServiceProvider);
          final r = await loc.requestWhenInUse();
          if (r == LocationAccess.blocked) await loc.openAppSettings();
          await actions.ref
              .read(homeControllerProvider.notifier)
              .checkLocationProblem();
        },
      );
    } else if (!online) {
      warning = _ProblemBar(
        icon: Icons.wifi_off_rounded,
        text: l10n.locNoInternet,
        neutral: true,
      );
    } else if (!s.visibleToBuyers) {
      final move =
          s.hiddenReason == UnseenReason.unansweredMove ||
          s.pendingMoveQuestion;
      warning = _UnseenRow(
        text: s.hiddenText ?? (move ? l10n.unseenMove : l10n.unseenStale),
        action: move ? l10n.answer : l10n.hereNow,
        onTap: move ? actions.askMove : actions.hereNow,
      );
    }
    final unseen = !s.visibleToBuyers || problem != null;

    return LapakCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Dot(color: unseen ? kl.warning : kl.success),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  keliling
                      ? l10n.sessionKeliling
                      : l10n.sessionMangkal(s.spot?.name ?? ''),
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 22),
            child: Text(
              meta,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: keliling && fresh && online && !queued
                    ? kl.success
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: keliling ? FontWeight.w600 : null,
              ),
            ),
          ),
          if (keliling && warning == null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: busy ? null : actions.hereNow,
                icon: const Icon(Icons.my_location_rounded),
                label: Text(l10n.hereNow),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ),
          if (warning != null) ...[const SizedBox(height: 12), warning],
          if (s.otherDeviceActive) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: kl.infoSoft,
                borderRadius: BorderRadius.circular(KlRadius.sm),
              ),
              child: Row(
                children: [
                  Icon(Icons.devices_rounded, color: kl.info, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.otherDevice,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: kl.info,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Semantics(
            label: l10n.modeGroup,
            child: SegmentedButton<SaleMode>(
              key: const Key('mode-segment'),
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                minimumSize: const Size.fromHeight(KlTapSize.button),
                textStyle: theme.textTheme.titleMedium,
              ),
              segments: [
                ButtonSegment(
                  value: SaleMode.keliling,
                  icon: const Icon(Icons.directions_walk_rounded),
                  label: Text(l10n.modeKeliling),
                ),
                ButtonSegment(
                  value: SaleMode.mangkal,
                  icon: const Icon(Icons.storefront_rounded),
                  label: Text(l10n.modeMangkal),
                ),
              ],
              selected: {s.mode},
              onSelectionChanged: busy || !online
                  ? null
                  : (v) => actions.switchMode(v.first),
            ),
          ),
          if (s.deliveryToggleVisible && delivery.enabled) ...[
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('delivery-now'),
              contentPadding: EdgeInsets.zero,
              value: s.deliveryNow,
              onChanged: actions.setDeliveryNow,
              title: Text(
                l10n.deliveryNowTitle,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                l10n.deliveryNowSub(
                  formatRupiah(delivery.fee),
                  _km(delivery.radiusKm),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: KlTapSize.button,
                  child: OutlinedButton.icon(
                    onPressed: actions.pause,
                    icon: const Icon(Icons.free_breakfast_outlined),
                    label: Text(l10n.pause),
                  ),
                ),
              ),
              const SizedBox(width: KlSpacing.betweenButtons),
              Expanded(child: _StopButton(onPressed: actions.stop)),
            ],
          ),
        ],
      ),
    );
  }
}

String _km(double km) => km == km.roundToDouble()
    ? km.toInt().toString()
    : km.toString().replaceAll('.', ',');

class _StopButton extends StatelessWidget {
  const _StopButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kl = KlColors.of(context);
    return SizedBox(
      height: KlTapSize.button,
      child: Semantics(
        label: l10n.stopSemantic,
        excludeSemantics: true,
        button: true,
        child: FilledButton.icon(
          key: const Key('stop-selling'),
          onPressed: onPressed,
          icon: const Icon(Icons.power_settings_new_rounded),
          label: Text(l10n.stop),
          style: FilledButton.styleFrom(
            backgroundColor: kl.ink,
            foregroundColor: kl.onInk,
          ),
        ),
      ),
    );
  }
}

class _RestingCard extends StatelessWidget {
  const _RestingCard({
    required this.session,
    required this.actions,
    required this.queued,
  });

  final ActiveSession session;
  final SessionActions actions;
  final bool queued;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    return LapakCard(
      color: kl.warningSoft,
      border: BorderSide(color: kl.warning.withAlpha(90)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.free_breakfast_rounded, color: kl.warning),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l10n.restTitle, style: theme.textTheme.titleLarge),
              ),
              if (queued) const KlPendingSignal(),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.restBody, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: KlTapSize.button,
                  child: Semantics(
                    label: l10n.resumeSemantic,
                    excludeSemantics: true,
                    button: true,
                    child: FilledButton.icon(
                      onPressed: actions.resume,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l10n.resume),
                      style: FilledButton.styleFrom(
                        backgroundColor: kl.success,
                        foregroundColor: kl.onSuccess,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: KlSpacing.betweenButtons),
              Expanded(child: _StopButton(onPressed: actions.stop)),
            ],
          ),
        ],
      ),
    );
  }
}

/// H27 bar lokasi bermasalah: satu kalimat + satu tombol 48 dp.
class _ProblemBar extends StatelessWidget {
  const _ProblemBar({
    required this.icon,
    required this.text,
    this.action,
    this.onTap,
    this.neutral = false,
  });

  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onTap;

  /// Internet putus: abu tanpa tombol.
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    final fg = neutral
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.error;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: neutral ? kl.surface2 : kl.dangerSoft,
        borderRadius: BorderRadius.circular(KlRadius.md),
        border: Border.all(
          color: neutral ? theme.colorScheme.outlineVariant : fg,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: neutral ? null : fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: fg,
              ),
              child: Text(action!),
            ),
        ],
      ),
    );
  }
}

/// Baris kuning "belum terlihat" (KPT-144).
class _UnseenRow extends StatelessWidget {
  const _UnseenRow({
    required this.text,
    required this.action,
    required this.onTap,
  });

  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    return Container(
      key: const Key('unseen-row'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kl.warningSoft,
        borderRadius: BorderRadius.circular(KlRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.visibility_off_rounded, color: kl.warning),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: kl.ink,
                foregroundColor: kl.onInk,
              ),
              child: Text(action),
            ),
          ),
        ],
      ),
    );
  }
}
