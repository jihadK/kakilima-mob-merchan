import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../common/admin_contact.dart';
import '../../../common/widgets/lapak_image.dart';
import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/catalog_item.dart';
import 'catalog_controller.dart';

/// H22 Dagangan: daftar + sakelar Tersedia/Habis 1 ketukan (PR-01).
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  /// Urutan sementara saat mode "Atur urutan"; null = mode biasa.
  List<CatalogItem>? _sorting;
  bool _dirty = false;
  bool _savingSort = false;

  void _startSort(Catalog c) => setState(() {
    _sorting = [...c.items];
    _dirty = false;
  });

  void _move(int from, int to) {
    final list = _sorting!;
    if (to < 0 || to >= list.length) return;
    setState(() {
      final item = list.removeAt(from);
      list.insert(to, item);
      _dirty = true;
    });
  }

  Future<void> _finishSort() async {
    final l10n = AppLocalizations.of(context);
    if (!_dirty) {
      setState(() => _sorting = null);
      return;
    }
    setState(() => _savingSort = true);
    try {
      await ref.read(catalogControllerProvider.notifier).reorder([
        for (final p in _sorting!) p.id,
      ]);
      if (!mounted) return;
      setState(() => _sorting = null);
      showKlToast(context, l10n.sortSaved, icon: Icons.check_rounded);
    } on KlApiException catch (e) {
      if (mounted) {
        showKlToast(
          context,
          e.isOffline ? KlLocalizations.of(context).needsInternet : e.message,
        );
      }
    } finally {
      if (mounted) setState(() => _savingSort = false);
    }
  }

  Future<void> _leaveSort() async {
    final l10n = AppLocalizations.of(context);
    if (!_dirty) {
      setState(() => _sorting = null);
      return;
    }
    final save = await showKlConfirmDialog(
      context,
      title: l10n.sortLeaveTitle,
      body: l10n.sortLeaveBody,
      confirmLabel: KlLocalizations.of(context).save,
      cancelLabel: l10n.sortDiscard,
      tone: KlConfirmTone.primary,
    );
    if (!mounted) return;
    if (save) {
      await _finishSort();
    } else {
      setState(() => _sorting = null);
    }
  }

  Future<void> _toggle(CatalogItem p, bool v) async {
    final l10n = AppLocalizations.of(context);
    final core = KlLocalizations.of(context);
    final c = ref.read(catalogControllerProvider.notifier);
    final outcome = await c.toggle(p, v);
    if (!mounted) return;
    switch (outcome) {
      case ToggleOutcome.needsStock:
        await _askStock(p);
      case ToggleOutcome.sent || ToggleOutcome.queued:
        showKlToast(
          context,
          l10n.toastAvailability(
            p.name,
            v ? core.availableLabel : core.unavailableLabel,
          ),
        );
      case ToggleOutcome.rejected:
        showKlToast(context, l10n.saveFailed);
    }
  }

  Future<void> _askStock(CatalogItem p) async {
    final l10n = AppLocalizations.of(context);
    final qty = await showKlSheet<int>(
      context,
      builder: (_) => _StockSheet(name: p.name),
    );
    if (qty == null || !mounted) return;
    try {
      await ref
          .read(catalogControllerProvider.notifier)
          .saveStockAndAvailable(p, qty);
      if (!mounted) return;
      showKlToast(
        context,
        l10n.toastAvailability(
          p.name,
          KlLocalizations.of(context).availableLabel,
        ),
      );
    } on KlApiException catch (e) {
      if (mounted) {
        showKlToast(context, e.isOffline ? l10n.saveNeedsInternet : e.message);
      }
    }
  }

  void _askAdmin(CatalogItem p) {
    final l10n = AppLocalizations.of(context);
    final who = adminMessageIdentity(ref);
    openAdminWhatsApp(
      context,
      ref,
      title: l10n.waTitleAsk,
      message: l10n.waProductHidden(
        who.name,
        who.business,
        p.name,
        p.hiddenByAdmin?.reason ?? '-',
      ),
    );
  }

  void _askHelp() {
    final l10n = AppLocalizations.of(context);
    final who = adminMessageIdentity(ref);
    openAdminWhatsApp(
      context,
      ref,
      title: l10n.waTitleHelp,
      message: l10n.waFillCatalog(who.name, who.business),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(catalogControllerProvider);
    final ctrl = ref.read(catalogControllerProvider.notifier);
    final catalog = st.catalog;
    final sorting = _sorting;

    Widget body;
    if (st.load.firstLoad) {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: const [_SkeletonRow(), _SkeletonRow(), _SkeletonRow()],
      );
    } else if (st.load.firstError) {
      body = ListView(
        padding: const EdgeInsets.all(20),
        children: [
          KlStateMessage(
            icon: st.load.isOffline
                ? Icons.wifi_off_rounded
                : Icons.error_outline_rounded,
            tone: KlBannerTone.warn,
            title: l10n.catalogLoadFailed,
            body: l10n.loadFailedBody,
            action: KlBigButton(
              label: KlLocalizations.of(context).retry,
              icon: Icons.refresh_rounded,
              onPressed: ctrl.load,
            ),
          ),
        ],
      );
    } else if (catalog == null || catalog.items.isEmpty) {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        children: [
          const Center(child: KlCartIllustration(width: 220)),
          const SizedBox(height: 16),
          Text(
            l10n.catalogEmptyTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.catalogEmptyBody,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: KlTapSize.button,
            child: OutlinedButton.icon(
              onPressed: _askHelp,
              icon: const Icon(Icons.chat_outlined),
              label: Text(l10n.askAdminHelp),
            ),
          ),
        ],
      );
    } else if (sorting != null) {
      body = _SortList(items: sorting, onMove: _move, onReorder: _move);
    } else {
      body = RefreshIndicator(
        onRefresh: ctrl.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          children: [
            if (catalog.withoutPhoto > 0) ...[
              _PhotoReminder(n: catalog.withoutPhoto),
              const SizedBox(height: 12),
            ],
            for (final p in catalog.items)
              _ProductRow(
                key: ValueKey('product-${p.id}'),
                item: p,
                pending: st.pending.contains(p.id),
                onTap: () => context.push(AppRoutes.productEdit(p.id)),
                onToggle: (v) => _toggle(p, v),
                onAskAdmin: () => _askAdmin(p),
              ),
          ],
        ),
      );
    }

    final showAdd =
        sorting == null && !st.load.firstLoad && !st.load.firstError;
    return PopScope(
      canPop: sorting == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leaveSort();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MerchantOfflineBar(text: l10n.offlineChanges),
              MerchantHeader(
                big: true,
                title: sorting == null ? l10n.catalogTitle : l10n.sortTitle,
                subtitle: sorting != null
                    ? l10n.sortSub
                    : catalog == null || catalog.items.isEmpty
                    ? null
                    : l10n.catalogSummary(
                        catalog.available,
                        catalog.unavailable,
                      ),
                trailing: sorting != null
                    ? FilledButton(
                        key: const Key('sort-done'),
                        onPressed: _savingSort ? null : _finishSort,
                        child: Text(KlLocalizations.of(context).done),
                      )
                    : (catalog?.items.length ?? 0) > 1
                    ? OutlinedButton.icon(
                        key: const Key('sort-start'),
                        onPressed: () => _startSort(catalog!),
                        icon: const Icon(Icons.swap_vert_rounded),
                        label: Text(l10n.sortButton),
                      )
                    : null,
              ),
              Expanded(child: body),
            ],
          ),
        ),
        bottomNavigationBar: showAdd
            ? BottomActionBar(
                child: KlBigButton(
                  key: const Key('add-product'),
                  label: l10n.addProduct,
                  icon: Icons.add_rounded,
                  onPressed: () => context.push(AppRoutes.productNew),
                ),
              )
            : null,
      ),
    );
  }
}

class _PhotoReminder extends StatelessWidget {
  const _PhotoReminder({required this.n});

  final int n;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kl.warningSoft,
        borderRadius: BorderRadius.circular(KlRadius.lg),
      ),
      child: Row(
        children: [
          Icon(Icons.add_a_photo_outlined, color: kl.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.photoReminderTitle,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  l10n.photoReminderBody(n),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.item, this.size = 64});

  final CatalogItem item;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(KlRadius.md),
      child: LapakImage(
        url: item.thumbUrl,
        greyscale: !item.isAvailable,
        fallback: const NoPhotoBox(),
      ),
    ),
  );
}

class _PriceText extends StatelessWidget {
  const _PriceText({required this.item});

  final CatalogItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: item.priceLabel,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          if (item.unit != null)
            TextSpan(
              text: ' / ${item.unit}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      style: theme.textTheme.bodyLarge,
    );
  }
}

/// Komponen "Baris dagangan pedagang" (DESIGN_SYSTEM §6.1).
class _ProductRow extends StatelessWidget {
  const _ProductRow({
    super.key,
    required this.item,
    required this.pending,
    required this.onTap,
    required this.onToggle,
    required this.onAskAdmin,
  });

  final CatalogItem item;
  final bool pending;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final VoidCallback onAskAdmin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kl = KlColors.of(context);
    final p = item;
    final hidden = p.hiddenByAdmin;
    final muted = !p.isAvailable;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(KlRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(KlRadius.lg),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(KlRadius.lg),
              border: Border.all(
                color: hidden != null
                    ? theme.colorScheme.error.withAlpha(120)
                    : theme.colorScheme.outlineVariant,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Thumb(item: p),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: muted
                              ? theme.colorScheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                      _PriceText(item: p),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (p.updatedByAdmin) const KlAdminTag(),
                          if (pending) const KlPendingSignal(),
                          if (p.trackStock)
                            KlTag(
                              label: l10n.stockTag(p.stockQty ?? 0),
                              tone: (p.stockQty ?? 0) <= 0
                                  ? KlTagTone.primary
                                  : KlTagTone.neutral,
                            ),
                        ],
                      ),
                      if (!p.hasPhoto)
                        TextButton.icon(
                          onPressed: onTap,
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: Text(l10n.noPhotoAdd),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 40),
                            padding: EdgeInsets.zero,
                            foregroundColor: kl.warning,
                          ),
                        ),
                      if (hidden != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.fromLTRB(10, 8, 6, 4),
                          decoration: BoxDecoration(
                            color: kl.dangerSoft,
                            borderRadius: BorderRadius.circular(KlRadius.sm),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.visibility_off_rounded,
                                    size: 18,
                                    color: theme.colorScheme.error,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      l10n.hiddenBox(hidden.reason),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme.colorScheme.error,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              TextButton(
                                onPressed: onAskAdmin,
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 40),
                                ),
                                child: Text(l10n.askAdmin),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                KlAvailabilitySwitch(
                  key: Key('avail-${p.id}'),
                  value: p.isAvailable,
                  name: p.name,
                  semanticLabel: hidden == null
                      ? null
                      : '${p.name}, ${p.isAvailable ? KlLocalizations.of(context).availableLabel : KlLocalizations.of(context).unavailableLabel}, ${l10n.productHiddenSemantic}',
                  onChanged: onToggle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        KlSkeleton(height: 64, width: 64, radius: 14),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KlSkeleton(height: 18, widthFactor: 0.7),
              SizedBox(height: 10),
              KlSkeleton(height: 18, widthFactor: 0.4),
            ],
          ),
        ),
        SizedBox(width: 12),
        KlSkeleton(height: 36, width: 64, radius: 18),
      ],
    ),
  );
}

/// Mode "Atur urutan": panah ▲▼ 48 dp **dan** tahan-geser.
class _SortList extends StatelessWidget {
  const _SortList({
    required this.items,
    required this.onMove,
    required this.onReorder,
  });

  final List<CatalogItem> items;
  final void Function(int from, int to) onMove;
  final void Function(int from, int to) onReorder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: KlBanner(
            tone: KlBannerTone.info,
            icon: Icons.touch_app_outlined,
            body: l10n.sortHint,
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderItem: onReorder,
            itemBuilder: (context, i) {
              final p = items[i];
              return Padding(
                key: ValueKey('sort-${p.id}'),
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(4, 6, 8, 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(KlRadius.lg),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      ReorderableDragStartListener(
                        index: i,
                        child: Semantics(
                          label: l10n.dragHandle,
                          child: const SizedBox(
                            width: 40,
                            height: 48,
                            child: Icon(Icons.drag_indicator_rounded),
                          ),
                        ),
                      ),
                      _Thumb(item: p, size: 48),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          p.name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: i == 0 ? null : () => onMove(i, i - 1),
                        icon: const Icon(Icons.keyboard_arrow_up_rounded),
                        tooltip: '${l10n.moveUp} ${p.name}',
                      ),
                      IconButton(
                        onPressed: i == items.length - 1
                            ? null
                            : () => onMove(i, i + 1),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                        tooltip: '${l10n.moveDown} ${p.name}',
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Lembar "Isi jumlah stok dulu" (AT2-06).
class _StockSheet extends StatefulWidget {
  const _StockSheet({required this.name});

  final String name;

  @override
  State<_StockSheet> createState() => _StockSheetState();
}

class _StockSheetState extends State<_StockSheet> {
  int _qty = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.stockSheetTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(l10n.stockSheetBody(widget.name)),
        const SizedBox(height: 16),
        KlCounter(
          value: _qty,
          min: 1,
          max: CatalogRules.stockMax,
          semanticLabel: l10n.stockLabel,
          onChanged: (v) => setState(() => _qty = v.toInt()),
        ),
        const SizedBox(height: 16),
        KlBigButton(
          label: l10n.saveAndAvailable,
          icon: Icons.check_rounded,
          tone: KlButtonTone.success,
          onPressed: () => Navigator.pop(context, _qty),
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
