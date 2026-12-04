import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Tombol ikon bulat kecil (mis. tombol lonceng notifikasi di dashboard).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 42,
    this.iconSize = 22,
    this.color,
    this.iconColor,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final Color? color;
  final Color? iconColor;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bg = color ?? p.primary;
    final fg = iconColor ?? Colors.white;

    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, color: fg, size: iconSize),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Header bagian list: judul kiri + aksi/teks kanan ("Diskusi terbaru | Semua").
class ListSectionHeader extends StatelessWidget {
  const ListSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailingTap,
    this.trailingColor,
  });

  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;
  final Color? trailingColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.textPrimary),
          ),
        ),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailingTap,
            child: Text(
              trailing!,
              style: TextStyle(fontSize: 12, color: trailingColor ?? p.textMuted),
            ),
          ),
      ],
    );
  }
}

/// Kartu yang seluruh permukaannya bisa ditekan (dipakai utk item list).
///
/// Gabungan CardBox + InkWell yang sebelumnya ditulis manual di ForumScreen.
class TappableCard extends StatelessWidget {
  const TappableCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.radius = 16,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.cardBg,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: child,
        ),
      ),
    );
  }
}

/// Baris label kecil + isi, dipakai berpasangan di dalam Row/Column
/// ("Dosen: ..." / "Kelas: ..." pada kartu jadwal & mata kuliah).
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.label,
    required this.value,
    this.expand = false,
    this.labelSize = 12,
    this.valueSize = 14,
  });

  final String label;
  final String value;
  final bool expand;
  final double labelSize;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: labelSize, fontWeight: FontWeight.w600, color: p.primaryStrong),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontSize: valueSize, color: p.textBody, height: 1.4),
        ),
      ],
    );

    if (!expand) return column;
    return Expanded(child: column);
  }
}

/// Statistik angka besar di dalam kartu ("12 Mata Kuliah", "85% Rata-rata").
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.color,
    this.expand = false,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color? color;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tone = color ?? p.primaryStrong;

    final content = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: tone),
            const SizedBox(height: 8),
          ],
          Text(
            value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: tone, height: 1.1),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11.5, color: p.textMuted),
          ),
        ],
      ),
    );

    if (!expand) return content;
    return Expanded(child: content);
  }
}
