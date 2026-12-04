import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/forum_provider.dart';
import '../../theme.dart';
import '../../widgets/avatars/initials_avatar.dart';
import '../../widgets/labels/pill_tag.dart';
import '../../widgets/navigation/blue_header.dart';

class ThreadScreen extends ConsumerStatefulWidget {
  const ThreadScreen({super.key, required this.threadId});

  final String threadId;

  @override
  ConsumerState<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends ConsumerState<ThreadScreen> {
  final _reply = TextEditingController();

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  void _send() {
    final text = _reply.text.trim();
    if (text.isEmpty) return;
    ref.read(forumProvider.notifier).addReply(widget.threadId, text);
    _reply.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final thread = ref.watch(threadByIdProvider(widget.threadId));

    if (thread == null) {
      return Scaffold(
        backgroundColor: p.pageBg,
        body: Column(
          children: [
            const BlueHeader(title: 'Forum'),
            Expanded(child: Center(child: Text('Thread tidak ditemukan.', style: TextStyle(color: p.textMuted)))),
          ],
        ),
      );
    }

    final messages = thread.messages;

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          BlueHeader(title: 'Forum ${thread.courseName}'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              children: [
                PillTag(text: thread.courseName),
                const SizedBox(height: 8),
                Text(
                  thread.title,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(thread.body, style: TextStyle(fontSize: 13, color: p.textBody, height: 1.45)),
                const SizedBox(height: 16),
                for (final message in messages) _MessageBubble(message: message),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            color: p.pageBg,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: p.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _reply,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Tulis balasanmu...',
                        hintStyle: TextStyle(fontSize: 13, color: p.textMuted),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.send_rounded, size: 17, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mine = message.mine;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!mine) ...[
                InitialsAvatar(name: message.author, size: 28),
                const SizedBox(width: 6),
              ],
              Text(
                mine ? 'Kamu' : message.author,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.textMuted),
              ),
              const SizedBox(width: 6),
              Text(message.time, style: TextStyle(fontSize: 9, color: p.textFaint)),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: mine ? p.primary : p.cardBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              message.text,
              style: TextStyle(fontSize: 13, height: 1.45, color: mine ? Colors.white : p.textBody),
            ),
          ),
        ],
      ),
    );
  }
}

