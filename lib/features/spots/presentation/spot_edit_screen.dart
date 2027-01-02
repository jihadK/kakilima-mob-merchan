import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/admin_contact.dart';
import '../../../common/widgets/lapak_image.dart';
import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/stall_spot.dart';
import 'spots_controller.dart';

/// H26 Ubah tempat & jadwal (E48/E49/E50).
class SpotEditScreen extends ConsumerStatefulWidget {
  const SpotEditScreen({super.key, required this.spotId});

  final int spotId;

  @override
  ConsumerState<SpotEditScreen> createState() => _SpotEditScreenState();
}

class _SpotEditScreenState extends ConsumerState<SpotEditScreen> {
  final _name = TextEditingController();
  final _landmark = TextEditingController();
  StallSpot? _spot;
  List<ScheduleRow> _rows = [];
  String? _newPhoto;
  bool _removePhoto = false;
  bool _makePrimary = false;
  bool _schedulesChanged = false;
  bool _saving = false;
  String? _nameError;

  /// Galat per kartu jadwal (indeks → pesan).
  Map<int, String> _rowErrors = {};

  void _fill(StallSpot s) {
    _spot = s;
    _name.text = s.name;
    _landmark.text = s.landmark ?? '';
    _rows = [...s.schedules];
  }

  @override
  void dispose() {
    _name.dispose();
    _landmark.dispose();
    super.dispose();
  }

  Future<void> _pickTime(int i, {required bool start}) async {
    final l10n = AppLocalizations.of(context);
    final core = KlLocalizations.of(context);
    final r = _rows[i];
    final days = klDaysLabel(core, r.days);
    final picked = await showKlTimeGridSheet(
      context,
      title: start ? core.timeStartTitle : core.timeEndTitle,
      subtitle: start ? null : l10n.endTimeSub(days, r.start.label),
      initial: start ? r.start : r.end,
      nightStart: start ? null : r.start,
      nightDetail: start || r.days.length != 1
          ? null
          : (t) => l10n.nightDetail(
              klDayLong(core, r.days.first == 7 ? 1 : r.days.first + 1),
              t.label,
            ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _rows[i] = start ? r.copyWith(start: picked) : r.copyWith(end: picked);
      _schedulesChanged = true;
      _rowErrors = {};
    });
  }

  bool _validate() {
    final l10n = AppLocalizations.of(context);
    final core = KlLocalizations.of(context);
    final name = _name.text.trim();
    final errors = <int, String>{};
    for (var i = 0; i < _rows.length; i++) {
      final r = _rows[i];
      if (r.days.isEmpty) {
        errors[i] = l10n.noDaysError;
      } else if (r.zeroLength) {
        errors[i] = l10n.sameTimeError;
      }
    }
    if (errors.isEmpty) {
      // Cari baris yang bertumpuk: uji tiap baris terhadap baris sebelumnya.
      for (var i = 1; i < _rows.length; i++) {
        final day = findScheduleOverlapDay(_rows.sublist(0, i + 1));
        if (day != null) {
          errors[i] = l10n.overlapError(klDayLong(core, day));
          break;
        }
      }
    }
    setState(() {
      _nameError = name.length < 2 || name.length > 60
          ? l10n.spotNameRequired
          : null;
      _rowErrors = errors;
    });
    return _nameError == null && errors.isEmpty;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final spot = _spot!;
    if (!_validate()) return;
    final name = _name.text.trim();
    final landmark = _landmark.text.trim();
    final u = SpotUpdate(
      name: name == spot.name ? null : name,
      landmark: landmark == (spot.landmark ?? '') ? null : landmark,
      photoPath: _newPhoto,
      removePhoto: _removePhoto && _newPhoto == null,
      makePrimary: _makePrimary,
    );
    setState(() => _saving = true);
    final c = ref.read(spotsControllerProvider.notifier);
    try {
      var current = spot;
      if (!u.isEmpty) current = await c.update(spot, u);
      var warnings = const <String>[];
      if (_schedulesChanged) {
        final r = await c.replaceSchedules(current, _rows);
        warnings = r.warnings;
      }
      if (!mounted) return;
      showKlToast(
        context,
        warnings.isEmpty ? l10n.toastSpotUpdated : warnings.first,
        icon: Icons.check_rounded,
        duration: Duration(seconds: warnings.isEmpty ? 3 : 6),
      );
      context.pop();
    } on KlApiException catch (e) {
      if (!mounted) return;
      final scheduleErr = e.firstFieldError('schedules');
      setState(() {
        _nameError = e.firstFieldError('name') ?? _nameError;
        if (scheduleErr != null) _rowErrors = {_rows.length - 1: scheduleErr};
      });
      if (e.fieldErrors.isEmpty) {
        showKlToast(context, e.isOffline ? l10n.saveNeedsInternet : e.message);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final spot = _spot!;
    final yes = await showKlConfirmDialog(
      context,
      title: l10n.deleteTitle(spot.name),
      body: l10n.deleteSpotBody,
      confirmLabel: KlLocalizations.of(context).delete,
      confirmIcon: Icons.delete_outline_rounded,
    );
    if (!yes || !mounted) return;
    try {
      await ref.read(spotsControllerProvider.notifier).delete(spot);
      if (!mounted) return;
      showKlToast(context, l10n.toastDeleted(spot.name));
      context.pop();
    } on KlApiException catch (e) {
      if (mounted) showKlToast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = KlLocalizations.of(context);
    final theme = Theme.of(context);
    final st = ref.watch(spotsControllerProvider);
    if (_spot == null) {
      final found = st.data?.items
          .where((s) => s.id == widget.spotId)
          .firstOrNull;
      if (found != null) _fill(found);
    }
    final spot = _spot;
    final tz = st.data?.timezoneLabel ?? 'WIB';
    final online = ref.watch(klOnlineProvider);

    if (spot == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MerchantHeader(
                title: l10n.spotEditTitle,
                onBack: () => context.pop(),
              ),
              Expanded(
                child: st.loading
                    ? const Center(child: CircularProgressIndicator())
                    : Padding(
                        padding: const EdgeInsets.all(20),
                        child: KlStateMessage(
                          icon: Icons.error_outline_rounded,
                          tone: KlBannerTone.warn,
                          title: l10n.loadFailed,
                          body: l10n.loadFailedBody,
                          action: KlBigButton(
                            label: core.retry,
                            onPressed: ref
                                .read(spotsControllerProvider.notifier)
                                .load,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    }

    final photo = _newPhoto ?? (_removePhoto ? null : spot.photoUrl);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MerchantOfflineBar(text: l10n.offlineChanges),
            MerchantHeader(
              title: l10n.spotEditTitle,
              onBack: () => context.pop(),
              trailing: Wrap(
                spacing: 6,
                children: [
                  if (spot.isCurrent)
                    KlTag(label: l10n.inUse, tone: KlTagTone.success),
                  if (spot.updatedByAdmin) const KlAdminTag(),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  _MiniMap(spot: spot),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.pointNote,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final who = adminMessageIdentity(ref);
                          openAdminWhatsApp(
                            context,
                            ref,
                            title: l10n.waTitleAsk,
                            message: l10n.waWrongPoint(
                              who.name,
                              who.business,
                              spot.name,
                            ),
                          );
                        },
                        child: Text(l10n.askAdminShort),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('spot-name'),
                    controller: _name,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.placeNameLabel,
                      errorText: _nameError,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _landmark,
                    maxLength: 100,
                    decoration: InputDecoration(
                      labelText: '${l10n.landmarkLabel} ${l10n.optional}',
                      hintText: l10n.landmarkHint,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${l10n.spotPhotoLabel} ${l10n.optional}',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  if (photo != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(KlRadius.lg),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Semantics(
                          image: true,
                          label: l10n.spotPhotoSemantic(spot.name),
                          child: LapakImage(
                            url: photo,
                            fallback: const NoPhotoBox(),
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => setState(() {
                          _newPhoto = null;
                          _removePhoto = true;
                        }),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(l10n.photoRemove),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                  KlPhotoButtons(
                    primaryCamera: false,
                    onPick: (s) async {
                      final r = await ref.read(klPhotoPickerProvider).pick(s);
                      if (r is KlPickedPhoto && mounted) {
                        setState(() {
                          _newPhoto = r.path;
                          _removePhoto = false;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(l10n.scheduleTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(l10n.scheduleLead, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 12),
                  if (_rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.scheduleEmpty,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  for (var i = 0; i < _rows.length; i++)
                    _ScheduleCard(
                      key: ValueKey('sched-$i-${_rows.length}'),
                      row: _rows[i],
                      error: _rowErrors[i],
                      onDays: (d) => setState(() {
                        _rows[i] = _rows[i].copyWith(days: d);
                        _schedulesChanged = true;
                        _rowErrors = {};
                      }),
                      onStart: () => _pickTime(i, start: true),
                      onEnd: () => _pickTime(i, start: false),
                      onDelete: () => setState(() {
                        _rows.removeAt(i);
                        _schedulesChanged = true;
                        _rowErrors = {};
                      }),
                    ),
                  SizedBox(
                    height: KlTapSize.button,
                    child: OutlinedButton.icon(
                      key: const Key('add-schedule'),
                      onPressed: () => setState(() {
                        _rows.add(
                          const ScheduleRow(
                            days: {1, 2, 3, 4, 5},
                            start: KlTime(16, 0),
                            end: KlTime(21, 0),
                          ),
                        );
                        _schedulesChanged = true;
                      }),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.addSchedule),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.timezoneNote(tz), style: theme.textTheme.bodySmall),
                  const SizedBox(height: 20),
                  if (spot.isPrimary)
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.isPrimary,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ],
                    )
                  else
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _makePrimary,
                      onChanged: (v) => setState(() => _makePrimary = v),
                      title: Text(l10n.primaryToggle),
                      subtitle: Text(l10n.primaryBody),
                    ),
                  const SizedBox(height: 20),
                  if (spot.isCurrent)
                    Text(
                      l10n.spotInUseNoDelete,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    )
                  else
                    Center(
                      child: TextButton.icon(
                        key: const Key('delete-spot'),
                        onPressed: _saving ? null : _delete,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(l10n.deleteSpotLink),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                          minimumSize: const Size(48, 48),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: online
            ? KlBigButton(
                key: const Key('spot-save'),
                label: _saving ? core.saving : core.save,
                loading: _saving,
                onPressed: _save,
              )
            : KlBigButton(
                label: l10n.saveNeedsInternet,
                tone: KlButtonTone.outline,
                onPressed: null,
              ),
      ),
    );
  }
}

/// Peta mini statis: titik tempat (tanpa geser). Peta Google menyusul saat
/// kunci Maps SDK tersedia; koordinat tetap ditampilkan.
class _MiniMap extends StatelessWidget {
  const _MiniMap({required this.spot});

  final StallSpot spot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    return Semantics(
      image: true,
      label: l10n.mapSemantic(spot.name),
      excludeSemantics: true,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: kl.surface2,
          borderRadius: BorderRadius.circular(KlRadius.lg),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _GridPainter(theme.colorScheme.outlineVariant),
              ),
            ),
            Center(
              child: Icon(
                Icons.location_on_rounded,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            Positioned(
              left: 12,
              bottom: 10,
              child: Text(
                '${spot.lat.toStringAsFixed(5)}, ${spot.lng.toStringAsFixed(5)}',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (var y = 0.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    super.key,
    required this.row,
    required this.error,
    required this.onDays,
    required this.onStart,
    required this.onEnd,
    required this.onDelete,
  });

  final ScheduleRow row;
  final String? error;
  final ValueChanged<Set<int>> onDays;
  final VoidCallback onStart;
  final VoidCallback onEnd;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = KlLocalizations.of(context);
    final theme = Theme.of(context);
    final days = row.days.isEmpty
        ? l10n.scheduleNoDays
        : klDaysLabel(core, row.days);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(KlRadius.lg),
          border: Border.all(
            color: error != null
                ? theme.colorScheme.error
                : theme.colorScheme.outlineVariant,
            width: error != null ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.scheduleSummary(days, row.start.label, row.end.label),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  tooltip: l10n.deleteSchedule,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KlDayChips(days: row.days, onChanged: onDays),
                  const SizedBox(height: 12),
                  KlTimeRangeButtons(
                    start: row.start,
                    end: row.end,
                    onTapStart: onStart,
                    onTapEnd: onEnd,
                  ),
                  if (row.crossesMidnight) ...[
                    const SizedBox(height: 8),
                    const KlNextDayNote(),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      error!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
