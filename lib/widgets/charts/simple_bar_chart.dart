import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

/// Bar chart sederhana (tanpa package tambahan) untuk halaman statistik.
class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({
    super.key,
    required this.values,
    required this.labels,
    required this.maxValue,
    this.height = 120,
    this.showValue = false,
    this.valueSuffix = '',
  });

  final List<int> values;
  final List<String> labels;
  final int maxValue;
  final double height;
  final bool showValue;
  final String valueSuffix;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: height + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < values.length; i++)
            Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (showValue)
                  Text(
                    values[i].toString() + valueSuffix,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.textPrimary),
                  ),
                if (showValue) const SizedBox(height: 6),
                Container(
                  width: 26,
                  height: math.max(18.0, height * values[i] / maxValue),
                  decoration: BoxDecoration(color: p.primaryStrong, borderRadius: BorderRadius.circular(4)),
                ),
                const SizedBox(height: 8),
                Text(labels[i], style: TextStyle(fontSize: 11, color: p.textBody)),
              ],
            ),
        ],
      ),
    );
  }
}
