import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/admin_contact.dart';
import '../../../common/widgets/lapak_image.dart';
import '../../../common/widgets/merchant_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/catalog_repository.dart';
import '../../location/data/location_service.dart';
import '../domain/catalog_item.dart';
import 'catalog_controller.dart';

/// Foto di formulir: lama (punya id) atau baru (berkas lokal).
class _FormPhoto {
  _FormPhoto.old(CatalogPhoto p) : id = p.id, src = p.thumbUrl;
  const _FormPhoto.fresh(String path) : id = null, src = path;

  final int? id;
  final String src;

  bool get isNew => id == null;
}

/// H23 Tambah / Ubah dagangan: 3 isian utama (foto, nama, harga); sisanya
/// tertutup di "Isian lain" (PR-02).
class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.productId});

  /// Null = Tambah.
  final int? productId;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _desc = TextEditingController();
  final _unitOther = TextEditingController();
  final _moreKey = GlobalKey<KlMoreFieldsState>();

  CatalogItem? _item;
  List<_FormPhoto> _photos = [];
  String? _unit;
  bool _unitIsOther = false;
  bool _trackStock = false;
  int _stock = 0;
  bool _saving = false;
  bool _cameraDenied = false;
  bool _dirty = false;
  bool _submitted = false;
  String? _nameError;
  String? _priceError;
  String? _formError;

  bool get _editing => widget.productId != null;

  @override
  void initState() {
    super.initState();
    final id = widget.productId;
    if (id != null) {
      final item = ref.read(catalogControllerProvider.notifier).byId(id);
      if (item != null) _fill(item);
    }
    for (final c in [_name, _price, _desc, _unitOther]) {
      c.addListener(_markDirty);
    }
  }

  bool _filling = false;

  void _fill(CatalogItem p) {
    _filling = true;
    _item = p;
    _name.text = p.name;
    _price.text = klMoneyText(p.price);
    _desc.text = p.description ?? '';
    _unit = p.unit;
    _unitIsOther =
        p.unit != null && !CatalogRules.unitSuggestions.contains(p.unit);
    if (_unitIsOther) _unitOther.text = p.unit!;
    _trackStock = p.trackStock;
    _stock = p.stockQty ?? 0;
    _photos = [for (final f in p.photos) _FormPhoto.old(f)];
    _filling = false;
  }

  void _markDirty() {
    if (_filling) return;
    if (!_dirty && mounted) setState(() => _dirty = true);
    if (_submitted) _validate();
  }

  @override
  void dispose() {
    for (final c in [_name, _price, _desc, _unitOther]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _validate() {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    final price = klParseMoney(_price.text);
    final nameErr =
        name.length < CatalogRules.nameMin || name.length > CatalogRules.nameMax
        ? l10n.nameRequired
        : null;
    final priceErr =
        price == null ||
            price < CatalogRules.priceMin ||
            price > CatalogRules.priceMax
        ? l10n.priceRequired
        : null;
    setState(() {
      _nameError = nameErr;
      _priceError = priceErr;
    });
    return nameErr == null && priceErr == null;
  }

  bool get _duplicateName {
    final name = _name.text.trim().toLowerCase();
    if (name.isEmpty) return false;
    final items = ref.read(catalogControllerProvider).catalog?.items ?? [];
    return items.any(
      (p) => p.id != widget.productId && p.name.trim().toLowerCase() == name,
    );
  }

  Future<void> _pick(KlPhotoSource source, {bool replaceMain = false}) async {
    final r = await ref.read(klPhotoPickerProvider).pick(source);
    if (!mounted) return;
    switch (r) {
      case KlPickedPhoto(:final path):
        setState(() {
          _cameraDenied = false;
          final fresh = _FormPhoto.fresh(path);
          if (replaceMain && _photos.isNotEmpty) {
            _photos[0] = fresh;
          } else if (replaceMain) {
            _photos = [fresh];
          } else if (_photos.length < CatalogRules.maxPhotos) {
            _photos.add(fresh);
          }
          _dirty = true;
        });
      case KlPhotoDenied(:final source):
        if (source == KlPhotoSource.camera) {
          setState(() => _cameraDenied = true);
        } else {
          showKlToast(
            context,
            KlLocalizations.of(context).photoGalleryDeniedBody,
          );
        }
      case KlPhotoCancelled():
        break;
    }
  }

  void _removeAt(int i) => setState(() {
    _photos.removeAt(i);
    _dirty = true;
  });

  void _makeMain(int i) => setState(() {
    final p = _photos.removeAt(i);
    _photos.insert(0, p);
    _dirty = true;
  });

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _submitted = true);
    if (!_validate()) return;
    final unit = _unitIsOther ? _unitOther.text.trim() : _unit;
    final old = _item;
    final keptOld = [
      for (final p in _photos)
        if (!p.isNew) p.id!,
    ];
    final draft = CatalogDraft(
      name: _name.text.trim(),
      price: klParseMoney(_price.text)!,
      unit: unit == null || unit.isEmpty ? null : unit,
      description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
      newPhotoPaths: [
        for (final p in _photos)
          if (p.isNew) p.src,
      ],
      removePhotoIds: [
        for (final p in old?.photos ?? const <CatalogPhoto>[])
          if (!keptOld.contains(p.id)) p.id,
      ],
      photoOrder: old == null || keptOld.isEmpty ? null : keptOld,
      trackStock: _trackStock,
      stockQty: _trackStock ? _stock : null,
    );
    setState(() {
      _saving = true;
      _formError = null;
    });
    final repo = ref.read(catalogRepositoryProvider);
    try {
      var saved = old == null
          ? await repo.create(draft)
          : await repo.update(old.id, draft, updatedAt: old.updatedAt);
      // E42 menaruh foto baru di belakang; bila foto utama baru dipilih,
      // susun ulang dengan panggilan kedua (lihat laporan kebutuhan API).
      if (old != null && _photos.isNotEmpty && _photos.first.isNew) {
        final oldIds = old.photos.map((p) => p.id).toSet();
        final fresh = [
          for (final p in saved.photos)
            if (!oldIds.contains(p.id)) p.id,
        ];
        final rest = [
          for (final p in saved.photos)
            if (oldIds.contains(p.id)) p.id,
        ];
        if (fresh.isNotEmpty) {
          saved = await repo.update(
            old.id,
            CatalogDraft(
              name: draft.name,
              price: draft.price,
              unit: draft.unit,
              description: draft.description,
              trackStock: draft.trackStock,
              stockQty: draft.stockQty,
              photoOrder: [...fresh, ...rest],
            ),
            updatedAt: saved.updatedAt,
          );
        }
      }
      if (!mounted) return;
      ref.read(catalogControllerProvider.notifier).upsert(saved);
      showKlToast(
        context,
        saved.hasPhoto
            ? l10n.toastSavedItem(saved.name)
            : l10n.toastSavedNoPhoto,
        icon: Icons.check_rounded,
      );
      _dirty = false;
      context.pop();
    } on KlApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _nameError = e.firstFieldError('name') ?? _nameError;
        _priceError = e.firstFieldError('price') ?? _priceError;
        _formError = e.isOffline ? l10n.saveFailed : e.message;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final item = _item!;
    final yes = await showKlConfirmDialog(
      context,
      title: l10n.deleteTitle(item.name),
      body: l10n.deleteProductBody,
      confirmLabel: KlLocalizations.of(context).delete,
      confirmIcon: Icons.delete_outline_rounded,
    );
    if (!yes || !mounted) return;
    try {
      await ref.read(catalogRepositoryProvider).delete(item.id);
      if (!mounted) return;
      ref.read(catalogControllerProvider.notifier).removeLocal(item.id);
      showKlToast(context, l10n.toastDeleted(item.name));
      _dirty = false;
      context.pop();
    } on KlApiException catch (e) {
      if (mounted) {
        showKlToast(context, e.isOffline ? l10n.saveNeedsInternet : e.message);
      }
    }
  }

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showKlConfirmDialog(
      context,
      title: l10n.discardTitle,
      body: l10n.discardBody,
      confirmLabel: l10n.discard,
      cancelLabel: l10n.keepEditing,
    );
    if (discard && mounted) {
      _dirty = false;
      context.pop();
    }
  }

  String _moreSummary(AppLocalizations l10n) {
    final unit = _unitIsOther ? _unitOther.text.trim() : _unit;
    final extra = _photos.length > 1 ? _photos.length - 1 : 0;
    final parts = [
      if (unit != null && unit.isNotEmpty) l10n.summaryUnit(unit),
      if (_trackStock)
        _editing ? l10n.summaryStockN(_stock) : l10n.summaryStock,
      if (extra > 0) l10n.summaryPhotos(extra),
      if (_desc.text.trim().isNotEmpty) l10n.summaryDescription,
    ];
    return parts.isEmpty ? l10n.moreSummaryEmpty : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = KlLocalizations.of(context);
    final theme = Theme.of(context);
    final online = ref.watch(klOnlineProvider);
    final item = _item;
    final hidden = item?.hiddenByAdmin;
    final main = _photos.isEmpty ? null : _photos.first;
    if (_editing && item == null) {
      final found = widget.productId == null
          ? null
          : ref
                .watch(catalogControllerProvider)
                .catalog
                ?.items
                .where((p) => p.id == widget.productId)
                .firstOrNull;
      if (found != null) {
        _fill(found);
        return build(context);
      }
      return Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MerchantHeader(
                title: l10n.productEditTitle,
                onBack: () => context.pop(),
              ),
              const Expanded(child: Center(child: CircularProgressIndicator())),
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MerchantOfflineBar(text: l10n.offlineDraft),
              MerchantHeader(
                title: _editing ? l10n.productEditTitle : l10n.productAddTitle,
                onBack: () => Navigator.maybePop(context),
                trailing: item?.updatedByAdmin ?? false
                    ? const KlAdminTag()
                    : null,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    if (hidden != null) ...[
                      KlBanner(
                        tone: KlBannerTone.danger,
                        icon: Icons.visibility_off_rounded,
                        title: l10n.hiddenBannerTitle,
                        body: [
                          hidden.reason,
                          if (hidden.note != null) l10n.adminNote(hidden.note!),
                        ].join('\n'),
                        actions: [
                          OutlinedButton(
                            onPressed: () {
                              final who = adminMessageIdentity(ref);
                              openAdminWhatsApp(
                                context,
                                ref,
                                title: l10n.waTitleAsk,
                                message: l10n.waProductHidden(
                                  who.name,
                                  who.business,
                                  item!.name,
                                  hidden.reason,
                                ),
                              );
                            },
                            child: Text(l10n.askAdmin),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_cameraDenied) ...[
                      KlBanner(
                        tone: KlBannerTone.warn,
                        icon: Icons.no_photography_outlined,
                        title: core.photoCameraDeniedTitle,
                        body: core.photoCameraDeniedBody,
                        actions: [
                          OutlinedButton(
                            onPressed: () => ref
                                .read(locationServiceProvider)
                                .openAppSettings(),
                            child: Text(core.openPhoneSettings),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    _Label(
                      text: l10n.photoLabel,
                      hint: main == null ? l10n.photoLater : null,
                    ),
                    const SizedBox(height: 8),
                    if (main == null) ...[
                      SizedBox(
                        height: 150,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            const NoPhotoBox(icon: Icons.add_a_photo_outlined),
                            Align(
                              alignment: const Alignment(0, 0.6),
                              child: Text(
                                l10n.photoBoxHint,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      KlPhotoButtons(
                        enabled: !_saving,
                        onPick: (s) => _pick(s, replaceMain: true),
                      ),
                    ] else
                      _MainPhoto(
                        src: main.src,
                        uploading: _saving && main.isNew,
                        onChange: () async {
                          final s = await showKlSheet<KlPhotoSource>(
                            context,
                            builder: (ctx) => KlPhotoButtons(
                              longGalleryLabel: true,
                              onPick: (s) => Navigator.pop(ctx, s),
                            ),
                          );
                          if (s != null) await _pick(s, replaceMain: true);
                        },
                        onRemove: () => _removeAt(0),
                      ),
                    const SizedBox(height: 18),
                    TextField(
                      key: const Key('product-name'),
                      controller: _name,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: CatalogRules.nameMax,
                      decoration: InputDecoration(
                        labelText: l10n.nameLabel,
                        hintText: l10n.nameHint,
                        errorText: _nameError,
                        helperText: _nameError == null && _duplicateName
                            ? l10n.nameDuplicate
                            : null,
                        helperStyle: TextStyle(
                          color: KlColors.of(context).warning,
                          fontWeight: FontWeight.w600,
                        ),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 14),
                    KlMoneyField(
                      fieldKey: const Key('product-price'),
                      controller: _price,
                      label: l10n.priceLabel,
                      hint: '15.000',
                      errorText: _priceError,
                      helperText: _editing ? l10n.priceNote : null,
                    ),
                    const SizedBox(height: 16),
                    KlMoreFields(
                      key: _moreKey,
                      summary: _moreSummary(l10n),
                      children: [
                        _Label(text: l10n.unitLabel),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final u in CatalogRules.unitSuggestions)
                              KlPickChip(
                                label: u,
                                selected: !_unitIsOther && _unit == u,
                                onTap: () => setState(() {
                                  _unitIsOther = false;
                                  _unit = _unit == u ? null : u;
                                  _dirty = true;
                                }),
                              ),
                            KlPickChip(
                              label: l10n.other,
                              selected: _unitIsOther,
                              onTap: () => setState(() {
                                _unitIsOther = !_unitIsOther;
                                _dirty = true;
                              }),
                            ),
                          ],
                        ),
                        if (_unitIsOther) ...[
                          const SizedBox(height: 8),
                          TextField(
                            controller: _unitOther,
                            maxLength: CatalogRules.unitMax,
                            decoration: InputDecoration(
                              hintText: l10n.unitOtherHint,
                              counterText: '',
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        TextField(
                          controller: _desc,
                          minLines: 3,
                          maxLines: 5,
                          maxLength: CatalogRules.descriptionMax,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: l10n.descriptionLabel,
                            hintText: l10n.descriptionHint,
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _Label(
                          text: l10n.morePhotosLabel,
                          hint: '· ${l10n.photoCount(_photos.length)}',
                        ),
                        const SizedBox(height: 8),
                        _PhotoStrip(
                          photos: _photos,
                          onAdd: _photos.length >= CatalogRules.maxPhotos
                              ? null
                              : () async {
                                  final s = await showKlSheet<KlPhotoSource>(
                                    context,
                                    builder: (ctx) => KlPhotoButtons(
                                      longGalleryLabel: true,
                                      onPick: (s) => Navigator.pop(ctx, s),
                                    ),
                                  );
                                  if (s != null) await _pick(s);
                                },
                          onMakeMain: _makeMain,
                          onRemove: _removeAt,
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _trackStock,
                          onChanged: (v) => setState(() {
                            _trackStock = v;
                            _dirty = true;
                          }),
                          title: Text(l10n.trackStock),
                          subtitle: Text(l10n.trackStockBody),
                        ),
                        if (_trackStock) ...[
                          const SizedBox(height: 8),
                          KlCounter(
                            value: _stock,
                            max: CatalogRules.stockMax,
                            semanticLabel: l10n.stockLabel,
                            onChanged: (v) => setState(() {
                              _stock = v.toInt();
                              _dirty = true;
                            }),
                          ),
                        ],
                      ],
                    ),
                    if (_formError != null) ...[
                      const SizedBox(height: 12),
                      KlBanner(
                        tone: KlBannerTone.danger,
                        icon: Icons.error_outline_rounded,
                        body: _formError!,
                      ),
                    ],
                    if (_editing && item != null) ...[
                      const SizedBox(height: 28),
                      Center(
                        child: TextButton.icon(
                          key: const Key('delete-product'),
                          onPressed: _saving ? null : _delete,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: Text(l10n.deleteProductLink),
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                            minimumSize: const Size(48, 48),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomActionBar(
          child: online
              ? KlBigButton(
                  key: const Key('product-save'),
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
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text),
          if (hint != null)
            TextSpan(
              text: ' $hint',
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
      style: theme.textTheme.titleSmall,
    );
  }
}

class _MainPhoto extends StatelessWidget {
  const _MainPhoto({
    required this.src,
    required this.uploading,
    required this.onChange,
    required this.onRemove,
  });

  final String src;
  final bool uploading;
  final VoidCallback onChange;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(KlRadius.lg),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LapakImage(url: src, fallback: const NoPhotoBox()),
                if (uploading)
                  ColoredBox(
                    color: Colors.black.withAlpha(110),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            KlLocalizations.of(context).photoUploading,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: uploading ? null : onChange,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l10n.photoChange),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextButton.icon(
                onPressed: uploading ? null : onRemove,
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.photoRemove),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  minimumSize: const Size(48, 48),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Foto tambahan: foto pertama = utama; ketuk foto lain → Jadikan utama / Hapus.
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({
    required this.photos,
    required this.onAdd,
    required this.onMakeMain,
    required this.onRemove,
  });

  final List<_FormPhoto> photos;
  final VoidCallback? onAdd;
  final ValueChanged<int> onMakeMain;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < photos.length; i++)
          Semantics(
            button: true,
            label: i == 0 ? l10n.mainPhoto : l10n.makeMain,
            child: InkWell(
              borderRadius: BorderRadius.circular(KlRadius.md),
              onTap: () => showKlSheet<void>(
                context,
                builder: (ctx) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (i > 0)
                      KlBigButton(
                        label: l10n.makeMain,
                        icon: Icons.star_outline_rounded,
                        onPressed: () {
                          Navigator.pop(ctx);
                          onMakeMain(i);
                        },
                      ),
                    const SizedBox(height: 12),
                    KlDangerOutlineButton(
                      label: l10n.photoRemove,
                      onPressed: () {
                        Navigator.pop(ctx);
                        onRemove(i);
                      },
                    ),
                  ],
                ),
              ),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(KlRadius.md),
                  border: i == 0
                      ? Border.all(color: theme.colorScheme.primary, width: 3)
                      : null,
                ),
                clipBehavior: Clip.antiAlias,
                child: LapakImage(
                  url: photos[i].src,
                  fallback: const NoPhotoBox(),
                ),
              ),
            ),
          ),
        if (onAdd != null)
          SizedBox(
            width: 72,
            height: 72,
            child: OutlinedButton(
              onPressed: onAdd,
              style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
              child: Semantics(
                label: l10n.addPhoto,
                child: const Icon(Icons.add_a_photo_outlined),
              ),
            ),
          ),
      ],
    );
  }
}
