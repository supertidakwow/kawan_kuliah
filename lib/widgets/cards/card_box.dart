import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color, this.radius = 16, this.margin});

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final double radius;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.cardBg,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
