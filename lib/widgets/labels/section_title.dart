import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.textPrimary)),
        ),
        ?trailing,
      ],
    );
  }
}
