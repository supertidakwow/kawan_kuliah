import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

/// Label kecil biru seperti "Hari dan Jam", "Dosen", "RINGKASAN".
class InfoLabel extends StatelessWidget {
  const InfoLabel(this.text, {super.key, this.size = 12, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text(
      text,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w600, color: color ?? p.primaryStrong),
    );
  }
}
