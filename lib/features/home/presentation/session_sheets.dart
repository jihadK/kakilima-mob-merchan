import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../domain/home_summary.dart';

/// Isian H16/H17: nama + patokan + foto (foto dikirim lewat E48 sesudah E23,
/// karena `new_spot` E23 belum memuat foto).
class PlaceAnswer {
  const PlaceAnswer({this.name, this.landmark, this.photoPath});

  final String? name;
  final String? landmark;
  final String? photoPath;

  NewPlace get place => NewPlace(name: name, landmark: landmark);
}

String? _trimOrNull(String s) => s.trim().isEmpty ? null : s.trim();

/// Baris alamat terdeteksi (ikon pin).
class _AddressLine extends StatelessWidget {
  const _AddressLine({required this.address});

  final String? address;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.location_on_rounded, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            address ?? l10n.addressUnknown,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// H16 "Jualan di sini?" — sesi sudah tampil sebagai Keliling (KPT-140).
/// Hasil: isian tempat bila **Ya, mangkal di sini**; null = tetap Keliling.
Future<PlaceAnswer?> showJualanDiSiniSheet(
  BuildContext context, {
  String? address,
  String? suggestedName,
}) => showKlSheet<PlaceAnswer>(
  context,
  builder: (_) =>
      _PlaceSheet(jualan: true, address: address, suggestedName: suggestedName),
);

/// H17 "Mangkal di sini?" — mode belum berubah sampai "Ya" (AT2-38).
Future<PlaceAnswer?> showMangkalDiSiniSheet(
  BuildContext context, {
  String? address,
  String? suggestedName,
}) => showKlSheet<PlaceAnswer>(
  context,
  builder: (_) => _PlaceSheet(
    jualan: false,
    address: address,
    suggestedName: suggestedName,
  ),
);

class _PlaceSheet extends ConsumerStatefulWidget {
  const _PlaceSheet({required this.jualan, this.address, this.suggestedName});

  final bool jualan;
  final String? address;
  final String? suggestedName;

  @override
  ConsumerState<_PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends ConsumerState<_PlaceSheet> {
  late final _name = TextEditingController(text: widget.suggestedName ?? '');
  final _landmark = TextEditingController();
  String? _photo;

  @override
  void dispose() {
    _name.dispose();
    _landmark.dispose();
    super.dispose();
  }

  Future<void> _pick(KlPhotoSource s) async {
    final r = await ref.read(klPhotoPickerProvider).pick(s);
    if (r is KlPickedPhoto && mounted) setState(() => _photo = r.path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kl = KlColors.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.jualan) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: kl.successSoft,
              borderRadius: BorderRadius.circular(KlRadius.md),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: kl.success),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.jualanAlready,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: kl.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          widget.jualan ? l10n.jualanTitle : l10n.mangkalTitle,
          style: theme.textTheme.titleLarge,
        ),
        if (!widget.jualan) ...[
          const SizedBox(height: 4),
          Text(l10n.mangkalLead, style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: 12),
        _AddressLine(address: widget.address),
        const SizedBox(height: 16),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          maxLength: 60,
          decoration: InputDecoration(
            labelText: '${l10n.placeNameLabel} ${l10n.optional}',
            counterText: '',
          ),
        ),
        if (!widget.jualan) ...[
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
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: kl.success),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l10n.saved)),
                    ],
                  ),
                ),
              KlPhotoButtons(onPick: _pick, primaryCamera: false),
            ],
          ),
        ],
        const SizedBox(height: 20),
        KlBigButton(
          label: l10n.yesMangkalHere,
          icon: Icons.storefront_rounded,
          onPressed: () => Navigator.pop(
            context,
            PlaceAnswer(
              name: _trimOrNull(_name.text),
              landmark: _trimOrNull(_landmark.text),
              photoPath: _photo,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: KlTapSize.button,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              widget.jualan ? l10n.iKeliling : l10n.cancelKeepKeliling,
            ),
          ),
        ),
      ],
    );
  }
}

/// H18 dialog dalam app: tiga tombol bertumpuk 64 dp berbobot sama, tanpa
/// tombol tutup (Kembali = tutup; baris kuning tetap mengingatkan).
Future<MoveChoice?> showMoveQuestionDialog(
  BuildContext context, {
  required String spotName,
  int? distanceM,
}) {
  return showDialog<MoveChoice>(
    context: context,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      final theme = Theme.of(ctx);
      Widget option(MoveChoice c, IconData icon, String label) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: SizedBox(
          height: KlTapSize.buttonLarge,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(ctx, c),
            icon: Icon(icon),
            label: Text(label),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.onSurface,
            ),
          ),
        ),
      );
      return AlertDialog(
        icon: Icon(
          Icons.wrong_location_rounded,
          color: theme.colorScheme.primary,
          size: 40,
        ),
        title: Text(l10n.moveTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              distanceM == null
                  ? l10n.moveBody(spotName)
                  : l10n.moveBodyDistance(distanceM, spotName),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            option(
              MoveChoice.mangkalHere,
              Icons.storefront_rounded,
              l10n.moveMangkalHere,
            ),
            option(
              MoveChoice.keliling,
              Icons.directions_walk_rounded,
              l10n.moveKeliling,
            ),
            option(
              MoveChoice.stop,
              Icons.power_settings_new_rounded,
              l10n.moveStop,
            ),
          ],
        ),
      );
    },
  );
}

/// Konfirmasi Berhenti dari notifikasi (KPT-162): [Belum] [Berhenti].
Future<bool> showStopFromNotificationDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showKlConfirmDialog(
    context,
    title: l10n.stopConfirmTitle,
    body: l10n.stopConfirmBody,
    confirmLabel: l10n.stop,
    cancelLabel: l10n.stopConfirmNo,
    confirmIcon: Icons.power_settings_new_rounded,
    tone: KlConfirmTone.ink,
  );
}
