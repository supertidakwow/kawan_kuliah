import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.feature,
    required this.description,
    required this.icon,
  });

  final String feature;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: p.cardBg,
                  child: Icon(icon, color: p.primaryStrong, size: 32),
                ),
                const SizedBox(height: 24),
                Text(feature, style: context.txt.titleMedium),
                const SizedBox(height: 4),
                Text('Coming soon', style: context.txt.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(description, style: TextStyle(color: p.textBody), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
