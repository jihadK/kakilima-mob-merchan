import 'dart:io';

import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

/// Gambar dagangan / tempat / lapak dari URL salinan publik, berkas lokal
/// (foto baru yang belum diunggah), atau `sample:<jenis>` (data contoh, digambar
/// tanpa jaringan). Gagal dimuat → [fallback].
class LapakImage extends StatelessWidget {
  const LapakImage({
    super.key,
    required this.url,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.greyscale = false,
  });

  final String? url;
  final Widget fallback;
  final BoxFit fit;

  /// Habis: abu-abu 55% (DESIGN_SYSTEM §6.1).
  final bool greyscale;

  static bool isSample(String? url) => url?.startsWith('sample:') ?? false;

  @override
  Widget build(BuildContext context) {
    final u = url;
    Widget child;
    if (u == null || u.isEmpty) {
      child = fallback;
    } else if (isSample(u)) {
      child = _SampleArt(kind: u.substring(7));
    } else if (u.startsWith('http')) {
      child = Image.network(
        u,
        fit: fit,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (context, w, p) =>
            p == null ? w : ColoredBox(color: KlColors.of(context).surface2),
      );
    } else {
      child = Image.file(
        File(u.replaceFirst('file://', '')),
        fit: fit,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (!greyscale) return child;
    return Opacity(
      opacity: 0.55,
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.33, 0.59, 0.11, 0, 0, //
          0.33, 0.59, 0.11, 0, 0, //
          0.33, 0.59, 0.11, 0, 0, //
          0, 0, 0, 1, 0,
        ]),
        child: child,
      ),
    );
  }
}

/// Ilustrasi pengganti untuk data contoh (DESIGN_SYSTEM §8 ilustrasi makanan).
class _SampleArt extends StatelessWidget {
  const _SampleArt({required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context) {
    if (kind == 'lapak') {
      return KlHeroBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: KlCartIllustration(width: 260),
          ),
        ),
      );
    }
    final (icon, bg, fg) = switch (kind) {
      'es-teh' => (
        Icons.local_cafe_rounded,
        const Color(0xFFFFEDD5),
        const Color(0xFF9A3412),
      ),
      'mie-ayam' => (
        Icons.ramen_dining_rounded,
        const Color(0xFFFEF3C7),
        const Color(0xFFB45309),
      ),
      'paket' => (
        Icons.takeout_dining_rounded,
        const Color(0xFFF5E6D8),
        const Color(0xFF7C2D12),
      ),
      'bakso-telur' => (
        Icons.egg_alt_rounded,
        const Color(0xFFFFE4CC),
        const Color(0xFFC2410C),
      ),
      _ => (
        Icons.rice_bowl_rounded,
        const Color(0xFFFFE4CC),
        const Color(0xFFC2410C),
      ),
    };
    return ExcludeSemantics(
      child: ColoredBox(
        color: bg,
        child: LayoutBuilder(
          builder: (context, c) => Center(
            child: Icon(icon, color: fg, size: c.biggest.shortestSide * 0.55),
          ),
        ),
      ),
    );
  }
}

/// Kotak "belum ada foto": `--c-surface-2` bergaris putus-putus + ikon kamera.
class NoPhotoBox extends StatelessWidget {
  const NoPhotoBox({super.key, this.icon = Icons.photo_camera_outlined});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: DashedBorderPainter(color: scheme.outline, radius: KlRadius.md),
      child: Container(
        decoration: BoxDecoration(
          color: KlColors.of(context).surface2,
          borderRadius: BorderRadius.circular(KlRadius.md),
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: scheme.onSurfaceVariant),
      ),
    );
  }
}

/// Garis putus-putus 2 dp bersudut (kotak foto kosong, kartu tempat "akan diganti").
class DashedBorderPainter extends CustomPainter {
  DashedBorderPainter({
    required this.color,
    this.radius = 20,
    this.strokeWidth = 2,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(strokeWidth / 2);
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
