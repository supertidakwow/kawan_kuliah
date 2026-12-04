import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/content_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../theme.dart';
import '../../widgets/labels/info_label.dart';
import '../../widgets/navigation/blue_header.dart';

class QuizModelScreen extends ConsumerWidget {
  const QuizModelScreen({super.key, required this.courseId});

  final String courseId;

  static const _keys = ['flashcard', 'multiple_choice', 'essay'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final models = ref.watch(quizModelsProvider);

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const BlueHeader(title: 'Latihan Soal'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              children: [
                const InfoLabel('LATIHAN SOAL', size: 11),
                const SizedBox(height: 8),
                Text(
                  'Pilih model soal',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: p.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Belajar dengan cara yang paling cocok untukmu.',
                  style: TextStyle(fontSize: 13, color: p.textMuted),
                ),
                const SizedBox(height: 20),
                for (var i = 0; i < models.length; i++)
                  GestureDetector(
                    onTap: () {
                      ref.read(quizProvider.notifier).chooseModel(_keys[i]);
                      context.push('/courses/$courseId/quiz/play/${_keys[i]}');
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: p.cardBg, borderRadius: BorderRadius.circular(8)),
                            child: Text(
                              '0${i + 1}',
                              style: TextStyle(fontSize: 12, color: p.primaryStrong, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  models[i].title,
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.textPrimary),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  models[i].description,
                                  style: TextStyle(fontSize: 12, color: p.textMuted),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_rounded, size: 20, color: p.primary),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    'Pilih salah satu model untuk mulai belajar.',
                    style: TextStyle(fontSize: 12, color: p.textMuted),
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
