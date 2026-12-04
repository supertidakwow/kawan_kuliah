import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Opsi chip filter (dipakai utk filter forum, kategori, dsb).
class FilterChipOption extends StatelessWidget {
  const FilterChipOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? p.primary : p.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? p.primary : p.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : p.textBody,
          ),
        ),
      ),
    );
  }
}

/// Baris daftar berjudul + status badge berwarna (mis. "Selesai", "Berjalan").
class StatusListTile extends StatelessWidget {
  const StatusListTile({
    super.key,
    required this.title,
    required this.statusText,
    required this.statusColor,
    this.subtitle,
    this.onTap,
  });

  final String title;
  final String statusText;
  final Color statusColor;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: p.textPrimary),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(fontSize: 12.5, color: p.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: statusColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Overlay "Silakan tunggu..." — bungkus Stack body dengan ini saat loading.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.child,
    this.isLoading = false,
    this.message = 'Memuat...',
  });

  final Widget child;
  final bool isLoading;
  final String message;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.25),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: p.primary, strokeWidth: 2.5),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        style: TextStyle(fontSize: 13, color: p.textBody),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Notifikasi ringan dalam aplikasi (banner warna success/danger/warning).
class AppNotice extends StatelessWidget {
  const AppNotice({
    super.key,
    required this.message,
    this.type = NoticeType.info,
    this.onDismiss,
  });

  final String message;
  final NoticeType type;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final (Color bg, Color fg, IconData icon) = switch (type) {
      NoticeType.success => (p.success, p.success, Icons.check_circle_outline_rounded),
      NoticeType.error => (p.danger, p.danger, Icons.error_outline_rounded),
      NoticeType.warning => (p.warning, p.warning, Icons.warning_amber_rounded),
      NoticeType.info => (p.primary, p.primaryStrong, Icons.info_outline_rounded),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: bg.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 12.5, color: fg, height: 1.4),
            ),
          ),
          if (onDismiss != null)
            GestureDetector(
              onTap: onDismiss,
              child: Icon(Icons.close_rounded, size: 16, color: fg),
            ),
        ],
      ),
    );
  }
}

enum NoticeType { info, success, warning, error }
