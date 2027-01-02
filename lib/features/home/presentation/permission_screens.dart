import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../location/data/location_service.dart';

/// H19 Izin lokasi. Hasil `pop(true)` bila diizinkan.
class LocationPermissionScreen extends ConsumerStatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  ConsumerState<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState
    extends ConsumerState<LocationPermissionScreen> {
  bool _denied = false;
  bool _busy = false;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // Kembali dari Pengaturan HP sudah diizinkan → lanjut.
    _life = AppLifecycleListener(onResume: _recheck);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _recheck() async {
    final s = await ref.read(locationServiceProvider).whenInUseStatus();
    if (s == LocationAccess.granted && mounted) Navigator.pop(context, true);
  }

  Future<void> _allow() async {
    setState(() => _busy = true);
    final loc = ref.read(locationServiceProvider);
    final r = await loc.requestWhenInUse();
    if (!mounted) return;
    setState(() => _busy = false);
    if (r == LocationAccess.granted) {
      Navigator.pop(context, true);
    } else {
      setState(() => _denied = true);
      if (r == LocationAccess.blocked) await loc.openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: KlHeroBackground(
              child: SafeArea(
                bottom: false,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  children: [
                    const Center(child: KlCartIllustration(width: 260)),
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.permTitle,
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: l10n.permLeadBold,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: ' ${l10n.permLeadRest}'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (_denied) ...[
                      const SizedBox(height: 20),
                      KlBanner(
                        tone: KlBannerTone.danger,
                        icon: Icons.location_off_rounded,
                        title: l10n.permDeniedTitle,
                        body: l10n.permDeniedBody,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_denied)
                    KlBigButton(
                      label: l10n.openSettings,
                      icon: Icons.settings_rounded,
                      onPressed: () =>
                          ref.read(locationServiceProvider).openAppSettings(),
                    )
                  else
                    KlBigButton(
                      key: const Key('perm-allow'),
                      label: l10n.permAllow,
                      icon: Icons.my_location_rounded,
                      loading: _busy,
                      onPressed: _allow,
                    ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(l10n.later),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// H20 Lokasi latar — prominent disclosure, **wajib** sebelum dialog sistem
/// (D2-06). Hasil `pop(true)` bila "Izinkan sepanjang waktu" dipilih.
class BackgroundPermissionScreen extends ConsumerStatefulWidget {
  const BackgroundPermissionScreen({super.key});

  @override
  ConsumerState<BackgroundPermissionScreen> createState() =>
      _BackgroundPermissionScreenState();
}

class _BackgroundPermissionScreenState
    extends ConsumerState<BackgroundPermissionScreen> {
  bool _busy = false;

  Future<void> _continue() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    // Panduan singkat sebelum dialog sistem.
    showKlToast(
      context,
      l10n.bgGuide,
      icon: Icons.info_outline_rounded,
      duration: const Duration(seconds: 5),
    );
    final r = await ref.read(locationServiceProvider).requestBackground();
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.pop(context, r == LocationAccess.granted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget point(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(KlRadius.md),
            ),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                Text(body, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                children: [
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.share_location_rounded,
                        size: 48,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.bgTitle,
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: l10n.bgLead1),
                        TextSpan(
                          text: l10n.bgLeadBold,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: l10n.bgLead2),
                      ],
                    ),
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  point(
                    Icons.wrong_location_outlined,
                    l10n.bgB1Title,
                    l10n.bgB1Body,
                  ),
                  point(
                    Icons.battery_saver_rounded,
                    l10n.bgB2Title,
                    l10n.bgB2Body,
                  ),
                  point(
                    Icons.power_settings_new_rounded,
                    l10n.bgB3Title,
                    l10n.bgB3Body,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KlBigButton(
                    key: const Key('bg-continue'),
                    label: l10n.continueLabel,
                    loading: _busy,
                    onPressed: _continue,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(l10n.later),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
