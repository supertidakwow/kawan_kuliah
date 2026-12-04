import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

class LinkText extends StatelessWidget {
  const LinkText({super.key, required this.label, this.onPressed, this.underline = true});

  final String label;
  final VoidCallback? onPressed;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onPressed,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: p.primaryStrong,
          decoration: underline ? TextDecoration.underline : TextDecoration.none,
          decorationColor: p.primaryStrong,
        ),
      ),
    );
  }
}
