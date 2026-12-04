import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

/// Header tanpa latar (judul biru) untuk halaman seperti Profile, FAQ, Tanya AI.
class PlainHeader extends StatelessWidget {
  const PlainHeader({super.key, required this.title, this.showBack = true, this.action});

  final String title;
  final bool showBack;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: SizedBox(
          height: 52,
          child: Stack(
            children: [
              if (showBack)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: p.primary, size: 26),
                    tooltip: 'Kembali',
                  ),
                ),
              Center(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: p.primary),
                ),
              ),
              if (action != null) Align(alignment: Alignment.centerRight, child: action!),
            ],
          ),
        ),
      ),
    );
  }
}
