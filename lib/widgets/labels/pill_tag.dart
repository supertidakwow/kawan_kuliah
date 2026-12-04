import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

class PillTag extends StatelessWidget {
  const PillTag({super.key, required this.text, this.background, this.foreground, this.fontSize = 12});

  final String text;
  final Color? background;
  final Color? foreground;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: background ?? p.cardAlt, borderRadius: BorderRadius.circular(8)),
      child: Text(
        text,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500, color: foreground ?? p.primaryStrong),
      ),
    );
  }
}
