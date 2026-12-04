import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/chat_provider.dart';
import '../../providers/courses_provider.dart';
import '../../theme.dart';
import '../../widgets/navigation/plain_header.dart';

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key, required this.courseId});

  final String courseId;

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    ref.read(chatProvider(widget.courseId).notifier).send(text);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final chat = ref.watch(chatProvider(widget.courseId));
    final course = ref.watch(courseByIdProvider(widget.courseId));
    final documents = course?.documents ?? const <CourseDocument>[];

    return Scaffold(
      backgroundColor: p.softBg,
      body: Column(
        children: [
          const PlainHeader(title: 'Tanya AI'),
          Expanded(
            child: chat.messages.isEmpty
                ? _EmptyChat()
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    itemCount: chat.messages.length + (chat.isSending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == chat.messages.length) {
                        return _Bubble(message: const AiMessage(text: 'Mengetik...', mine: false, time: ''), typing: true);
                      }
                      return _Bubble(message: chat.messages[index]);
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            color: p.softBg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (documents.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Dokumen Tersedia',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.primaryStrong),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.cardAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.primary.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      children: [
                        for (final document in documents)
                          GestureDetector(
                            onTap: () => ref
                                .read(chatProvider(widget.courseId).notifier)
                                .toggleDocument(document.name),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: chat.selectedDocuments.contains(document.name) ? p.primary : p.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Image.asset(
                                    document.type == DocType.pdf
                                        ? 'assets/images/doc_pdf.png'
                                        : 'assets/images/doc_word.png',
                                    width: 20,
                                    height: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      document.name,
                                      style: TextStyle(fontSize: 12, color: p.textPrimary),
                                    ),
                                  ),
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: chat.selectedDocuments.contains(document.name)
                                          ? p.primary
                                          : Colors.transparent,
                                      border: Border.all(color: p.border),
                                    ),
                                    child: chat.selectedDocuments.contains(document.name)
                                        ? const Icon(Icons.check, size: 12, color: Colors.white)
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 2),
                        SizedBox(
                          height: 34,
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: chat.selectedDocuments.isEmpty
                                ? null
                                : () => ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Dokumen dipakai sebagai konteks jawaban.')),
                                    ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: p.primary),
                              foregroundColor: p.primaryStrong,
                            ),
                            child: const Text('Gunakan Dokumen'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: p.primary.withValues(alpha: 0.55)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.attach_file_rounded, size: 19, color: p.textMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _input,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: 'Ketik pertanyaanmu di sini...',
                            hintStyle: TextStyle(fontSize: 13, color: p.textMuted),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      Icon(Icons.mic_none_rounded, size: 20, color: p.textMuted),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: chat.isSending ? null : _send,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/logo.png', width: 96, height: 96),
          const SizedBox(height: 14),
          Text(
            'Halo, ada yang bisa dibantu?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.primaryStrong),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, this.typing = false});

  final AiMessage message;
  final bool typing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mine = message.mine;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        decoration: BoxDecoration(
          color: mine ? p.primary : p.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(mine ? 14 : 2),
            bottomRight: Radius.circular(mine ? 2 : 14),
          ),
          border: mine ? null : Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              typing ? 'Mengetik...' : message.text,
              style: TextStyle(fontSize: 13, height: 1.45, color: mine ? Colors.white : p.textBody),
            ),
            if (message.time.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                message.time,
                style: TextStyle(
                  fontSize: 9,
                  color: mine ? Colors.white.withValues(alpha: 0.8) : p.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
