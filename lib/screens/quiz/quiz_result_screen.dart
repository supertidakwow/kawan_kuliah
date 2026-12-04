import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock_data.dart';
import '../../providers/quiz_provider.dart';
import '../../theme.dart';
import '../../widgets/buttons/outline_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/card_box.dart';
import '../../widgets/charts/score_ring.dart';
import '../../widgets/navigation/blue_header.dart';

class QuizResultScreen extends ConsumerWidget {
  const QuizResultScreen({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final state = ref.watch(quizProvider);
    final isEssay = state.model == 'essay';
    final questions = isEssay ? AppData.essayQuestions : AppData.quizQuestions;

    int correct = 0;
    if (isEssay) {
      correct = state.essayAnswers.values.where((answer) => answer.trim().isNotEmpty).length;
    } else {
      for (var i = 0; i < AppData.quizQuestions.length; i++) {
        if (state.answers[i] == AppData.quizQuestions[i].answerIndex) correct++;
      }
    }
    final total = questions.length;
    final score = total == 0 ? 0 : (correct * 100 / total).round();

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const BlueHeader(title: 'Latihan Soal'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              children: [
                Text(
                  'Hasil Latihan PWEB',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.textPrimary),
                ),
                const SizedBox(height: 20),
                CardBox(
                  radius: 16,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      ScoreRing(score: score),
                      const SizedBox(height: 14),
                      Text(
                        score >= 80 ? 'Kerja bagus!' : score >= 50 ? 'Terus berlatih!' : 'Ayo coba lagi!',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline_rounded, size: 16, color: p.success),
                          const SizedBox(width: 4),
                          Text('$correct Benar', style: TextStyle(fontSize: 12, color: p.textBody)),
                          const SizedBox(width: 18),
                          Icon(Icons.cancel_outlined, size: 16, color: p.danger),
                          const SizedBox(width: 4),
                          Text('${total - correct} Salah', style: TextStyle(fontSize: 12, color: p.textBody)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pembahasan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.textPrimary),
                ),
                const SizedBox(height: 10),
                if (isEssay)
                  for (var i = 0; i < AppData.essayQuestions.length; i++)
                    _EssayReview(index: i, answer: state.essayAnswers[i] ?? '')
                else
                  for (var i = 0; i < AppData.quizQuestions.length; i++)
                    _McqReview(index: i, selected: state.answers[i]),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Ulangi latihan',
                  onPressed: () {
                    ref.read(quizProvider.notifier).restart();
                    context.go('/courses/$courseId/quiz/play/${state.model ?? 'multiple_choice'}');
                  },
                ),
                const SizedBox(height: 10),
                OutlineButton(
                  label: 'Kembali ke mata kuliah',
                  onPressed: () => context.go('/courses/$courseId'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _McqReview extends StatelessWidget {
  const _McqReview({required this.index, required this.selected});

  final int index;
  final int? selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final question = AppData.quizQuestions[index];
    final isCorrect = selected == question.answerIndex;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCorrect ? p.success : p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
                size: 18,
                color: isCorrect ? p.success : p.danger,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Soal ${index + 1}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(question.question, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.textPrimary)),
          const SizedBox(height: 6),
          Text(
            'Jawabanmu: ${selected == null ? '-' : question.options[selected!]}',
            style: TextStyle(fontSize: 12, color: p.textBody),
          ),
          Text(
            'Jawaban benar: ${question.options[question.answerIndex]}',
            style: TextStyle(fontSize: 12, color: p.success),
          ),
          const SizedBox(height: 6),
          Text(question.explanation, style: TextStyle(fontSize: 12, color: p.textMuted, height: 1.4)),
        ],
      ),
    );
  }
}

class _EssayReview extends StatelessWidget {
  const _EssayReview({required this.index, required this.answer});

  final int index;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final question = AppData.essayQuestions[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Soal ${index + 1}',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.textMuted),
          ),
          const SizedBox(height: 8),
          Text(question.question, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.textPrimary)),
          const SizedBox(height: 6),
          Text('Jawabanmu:', style: TextStyle(fontSize: 12, color: p.textMuted)),
          Text(
            answer.trim().isEmpty ? '-' : answer,
            style: TextStyle(fontSize: 12, color: p.textBody, height: 1.4),
          ),
          const SizedBox(height: 6),
          Text('Jawaban benar:', style: TextStyle(fontSize: 12, color: p.textMuted)),
          Text(question.answerKey, style: TextStyle(fontSize: 12, color: p.success, height: 1.4)),
          const SizedBox(height: 6),
          Text(question.explanation, style: TextStyle(fontSize: 12, color: p.textMuted, height: 1.4)),
        ],
      ),
    );
  }
}
