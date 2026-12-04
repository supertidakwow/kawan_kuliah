import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/content_provider.dart';
import '../../theme.dart';
import '../../widgets/cards/card_box.dart';
import '../../widgets/navigation/blue_header.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const BlueHeader(title: 'Riwayat Notifikasi'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                for (final notification in notifications) ...[
                  CardBox(
                    radius: 12,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.notifications_active_outlined, size: 16, color: p.primaryStrong),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                notification.title,
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.textPrimary),
                              ),
                            ),
                            Text(notification.time, style: TextStyle(fontSize: 10, color: p.textMuted)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(notification.body, style: TextStyle(fontSize: 12, color: p.textBody, height: 1.45)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
