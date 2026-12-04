import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/content_provider.dart';
import '../../theme.dart';
import '../../widgets/navigation/plain_header.dart';

class FaqScreen extends ConsumerWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final faqs = ref.watch(faqsProvider);

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const PlainHeader(title: 'FAQ'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                for (var i = 0; i < faqs.length; i++)
                  _FaqTile(question: faqs[i].question, answer: faqs[i].answer, keepOpen: i == 0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.question, required this.answer, this.keepOpen = false});

  final String question;
  final String answer;
  final bool keepOpen;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  late bool _open = widget.keepOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GestureDetector(
      onTap: () => setState(() => _open = !_open),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _open ? p.primary : p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.question,
                    style: TextStyle(fontSize: 12, color: p.primaryStrong, height: 1.4),
                  ),
                ),
                Icon(
                  _open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: p.primary,
                ),
              ],
            ),
            if (_open) ...[
              const SizedBox(height: 8),
              Text(
                widget.answer,
                style: TextStyle(fontSize: 12, color: p.textBody, height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
