import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';

import '../../../l10n/gen/app_localizations.dart';

/// Layar sambutan kerangka app Pedagang: tema pedagang (teks dasar 18,
/// tombol 72dp, tepi 16), hero lebih pendek (ilustrasi ±220px, §8).
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final metrics = KlMetrics.of(context);
    final env = ref.watch(klEnvProvider);

    return Scaffold(
      body: KlHeroBackground(
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                          metrics.screenPadding, 24, metrics.screenPadding, 8),
                      child: Text(l10n.appName,
                          style: theme.textTheme.headlineMedium),
                    ),
                    const Center(child: KlCartIllustration(width: 220)),
                    Container(
                      padding: EdgeInsets.fromLTRB(metrics.screenPadding, 36,
                          metrics.screenPadding, 32),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLowest,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(KlRadius.xxl)),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.shadow.withAlpha(20),
                            blurRadius: 24,
                            offset: const Offset(0, -8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.welcomeTitle,
                              style: theme.textTheme.headlineSmall),
                          const SizedBox(height: KlSpacing.sm),
                          Text(
                            l10n.welcomeSubtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: KlSpacing.xxxl),
                          KlBigButton(
                            label: l10n.welcomeStart,
                            icon: Icons.login_rounded,
                            size: KlButtonSize.xlarge,
                            onPressed: () => ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                  SnackBar(content: Text(l10n.comingSoon))),
                          ),
                          if (env.isDev) ...[
                            const SizedBox(height: KlSpacing.lg),
                            Text(
                              l10n.devApiInfo(env.apiBaseUrl),
                              style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
