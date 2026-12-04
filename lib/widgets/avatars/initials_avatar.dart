import 'package:material_ui/material_ui.dart';

import '../../models/user.dart';
import '../../theme.dart';

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.name, this.size = 36});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: p.cardBg, shape: BoxShape.circle),
      child: Text(
        initialsOf(name),
        style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w600, color: p.primaryStrong),
      ),
    );
  }
}
