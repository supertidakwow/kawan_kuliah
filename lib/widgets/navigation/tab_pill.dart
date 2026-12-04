import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

/// Tab pil "Jadwal / Statistik / Peringkat".
class TabPill extends StatelessWidget {
  const TabPill({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.primary : p.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: selected ? p.primary : p.primary.withValues(alpha: 0.55)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : p.primary,
          ),
        ),
      ),
    );
  }
}
