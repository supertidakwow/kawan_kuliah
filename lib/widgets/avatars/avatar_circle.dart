import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

class AvatarCircle extends StatelessWidget {
  const AvatarCircle({super.key, required this.size, this.showPhoto = false});

  final double size;
  final bool showPhoto;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (showPhoto) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: p.primary, width: 1.5)),
        child: ClipOval(
          child: Image.asset('assets/images/avatar.jpg', fit: BoxFit.cover, width: size, height: size),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle),
      child: Icon(Icons.person, size: size * 0.6, color: Colors.white),
    );
  }
}
