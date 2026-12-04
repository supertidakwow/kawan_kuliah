import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../buttons/primary_button.dart';

Future<T?> showAppDialog<T>(BuildContext context, Widget child) {
  final p = context.palette;
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (context) => Dialog(
      backgroundColor: p.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    ),
  );
}

/// Dialog sukses dengan ikon centang biru.
Future<void> showSuccessDialog(
  BuildContext context, {
  required String title,
  String buttonLabel = 'Kembali ke Menu Awal',
  VoidCallback? onDone,
}) async {
  final p = context.palette;
  await showAppDialog<void>(
    context,
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_circle_outline_rounded, size: 64, color: p.primary),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.textPrimary),
        ),
        const SizedBox(height: 20),
        PrimaryButton(label: buttonLabel, onPressed: () => Navigator.pop(context)),
      ],
    ),
  );
  onDone?.call();
}

/// Dialog konfirmasi dua tombol (Batal merah + aksi biru).
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required Widget body,
  String cancelLabel = 'Batal',
  String confirmLabel = 'Konfirmasi',
}) {
  final p = context.palette;
  return showAppDialog<bool>(
    context,
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.textPrimary)),
        const SizedBox(height: 16),
        body,
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: cancelLabel,
                color: p.danger,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(label: confirmLabel, onPressed: () => Navigator.pop(context, true)),
            ),
          ],
        ),
      ],
    ),
  );
}
