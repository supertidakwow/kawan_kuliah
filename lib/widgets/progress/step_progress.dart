import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

/// Bar progres tipis untuk "1 / 3 soal".
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: current / total,
              minHeight: 15,
              backgroundColor: p.cardAlt,
              valueColor: AlwaysStoppedAnimation<Color>(p.primary),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$current / $total soal',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.textPrimary),
        ),
      ],
    );
  }
}
