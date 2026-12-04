import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

/// Header biru dengan judul putih (dipakai halaman bertumpuk & sebagian tab).
class BlueHeader extends StatelessWidget {
  const BlueHeader({
    super.key,
    required this.title,
    this.showBack = true,
    this.action,
    this.onBack,
  });

  final String title;
  final bool showBack;
  final Widget? action;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: p.primary,
        child: Column(
          children: [
            SizedBox(height: top),
            Divider(height: 1, thickness: 1, color: Colors.white.withValues(alpha: 0.25)),
            SizedBox(
              height: 52,
              child: Stack(
                children: [
                  if (showBack)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: onBack ?? () => Navigator.maybePop(context),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 26),
                        tooltip: 'Kembali',
                      ),
                    ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ),
                  ),
                  if (action != null) Align(alignment: Alignment.centerRight, child: action!),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
