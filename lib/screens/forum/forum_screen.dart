import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/forum_provider.dart';
import '../../theme.dart';
import '../../widgets/avatars/initials_avatar.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/card_box.dart';
import '../../widgets/labels/pill_tag.dart';
import '../../widgets/navigation/blue_header.dart';

class ForumScreen extends ConsumerWidget {
  const ForumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final threads = ref.watch(forumProvider);

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const BlueHeader(title: 'Forum', showBack: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
              children: [
                Row(
                  children: [
                    Text(
                      'Diskusi terbaru',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.textPrimary),
                    ),
                    const Spacer(),
                    Text('Semua mata kuliah', style: TextStyle(fontSize: 12, color: p.textMuted)),
                  ],
                ),
                const SizedBox(height: 12),
                if (threads.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 50),
                    child: Center(child: Text('Belum ada diskusi.', style: TextStyle(color: p.textMuted))),
                  ),
                for (final thread in threads) ...[
                  CardBox(
                    padding: const EdgeInsets.all(14),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => context.push('/forum/${thread.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                PillTag(text: thread.courseName),
                                const Spacer(),
                                Text(thread.timeAgo, style: TextStyle(fontSize: 11, color: p.textMuted)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              thread.title,
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: p.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              thread.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13, color: p.textBody, height: 1.45),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                InitialsAvatar(name: thread.author, size: 34),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    thread.author,
                                    style: TextStyle(fontSize: 14, color: p.textPrimary),
                                  ),
                                ),
                                Icon(Icons.chat_bubble_outline_rounded, size: 15, color: p.primaryStrong),
                                const SizedBox(width: 4),
                                Text(
                                  '${thread.replies} balasan',
                                  style: TextStyle(fontSize: 12, color: p.primaryStrong),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 4),
                PrimaryButton(
                  label: '+  Tambah thread',
                  onPressed: () => context.push('/forum/new'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
