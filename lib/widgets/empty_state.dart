import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Tampilan kosong (empty state) dengan ikon besar + pesan.
///
/// Dipakai saat list kosong, misal: "Belum ada mata kuliah.",
/// "Belum ada diskusi." Ganti Center+Text manual di tiap layar.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon,
    this.title,
    this.padding = const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
    this.action,
  });

  final String message;
  final IconData? icon;
  final String? title;
  final EdgeInsets padding;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 48, color: p.textMuted),
            const SizedBox(height: 12),
          ],
          if (title != null) ...[
            Text(
              title!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.textPrimary),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: p.textMuted, height: 1.45),
          ),
          if (action != null) ...[
            const SizedBox(height: 16),
            action!,
          ],
        ],
      ),
    );
  }
}
