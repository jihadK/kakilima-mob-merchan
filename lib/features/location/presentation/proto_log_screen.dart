import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/domain/home_summary.dart';
import '../../home/presentation/home_controller.dart';
import '../data/proto_log.dart';
import '../data/session_tracker.dart';

/// Log purwarupa lokasi (dev, `KL_LOKASI_PROTO=true`) untuk uji di HP.
class ProtoLogScreen extends ConsumerStatefulWidget {
  const ProtoLogScreen({super.key});

  @override
  ConsumerState<ProtoLogScreen> createState() => _ProtoLogScreenState();
}

class _ProtoLogScreenState extends ConsumerState<ProtoLogScreen> {
  List<String> _lines = const [];
  ({bool keliling, bool geofence}) _status = (keliling: false, geofence: false);

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final lines = await ProtoLog.read();
    final status = await ref.read(sessionTrackerProvider).status();
    if (!mounted) return;
    setState(() {
      _lines = lines;
      _status = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tracker = ref.read(sessionTrackerProvider);
    final session = ref.watch(homeControllerProvider).session;
    String onOff(bool v) => v ? l10n.protoOn : l10n.protoOff;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MerchantHeader(
              title: l10n.protoTitle,
              onBack: () => context.pop(),
              trailing: IconButton(
                onPressed: _reload,
                icon: const Icon(Icons.refresh_rounded),
                tooltip: KlLocalizations.of(context).retry,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.protoLead, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Text(
                    l10n.protoStatus(
                      onOff(_status.keliling),
                      onOff(_status.geofence),
                    ),
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () async {
                          await tracker.testMoveQuestion(
                            session?.spot?.name ?? 'Depan SDN 3 Sukajadi',
                          );
                          await _reload();
                        },
                        child: Text(l10n.protoTestMove),
                      ),
                      OutlinedButton(
                        onPressed: () async {
                          await tracker.testStillSelling(
                            keliling:
                                session == null ||
                                session.mode == SaleMode.keliling,
                            spotName: session?.spot?.name,
                          );
                          await _reload();
                        },
                        child: Text(l10n.protoTestStill),
                      ),
                      TextButton(
                        onPressed: () async {
                          await ProtoLog.clear();
                          await _reload();
                        },
                        child: Text(l10n.protoClear),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            Expanded(
              child: _lines.isEmpty
                  ? Center(child: Text(l10n.protoEmpty))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: _lines.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          _lines[i],
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
