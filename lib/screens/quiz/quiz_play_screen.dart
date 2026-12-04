import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock_data.dart';
import '../../providers/quiz_provider.dart';
import '../../theme.dart';
import '../../widgets/buttons/outline_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/card_box.dart';
import '../../widgets/labels/pill_tag.dart';
import '../../widgets/navigation/blue_header.dart';
import '../../widgets/progress/step_progress.dart';

class QuizPlayScreen extends ConsumerStatefulWidget {
  const QuizPlayScreen({super.key, required this.courseId, required this.mode});

  final String courseId;
  final String mode;

  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen> {
  int _cardIndex = 0;
  bool _flipped = false;
  bool _flashcardDone = false;
  final _essay = TextEditingController();

  @override
  void dispose() {
    _essay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const BlueHeader(title: 'Latihan Soal'),
          Expanded(
            child: switch (widget.mode) {
              'flashcard' => _buildFlashcard(context),
              'essay' => _buildEssay(context),
              _ => _buildMultipleChoice(context),
            },
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Flashcard
  // -------------------------------------------------------------------------

  void _goToCard(int index, {required bool reset}) {
    setState(() {
      _cardIndex = index;
      if (reset) _flipped = false;
    });
  }

  void _nextCard(int total) {
    if (_cardIndex == total - 1) {
      setState(() => _flashcardDone = true);
    } else {
      _goToCard(_cardIndex + 1, reset: true);
    }
  }

  void _previousCard() {
    if (_cardIndex > 0) _goToCard(_cardIndex - 1, reset: true);
  }

  Widget _buildFlashcard(BuildContext context) {
    final p = context.palette;
    final cards = AppData.flashCards;

    if (_flashcardDone) return _buildFlashcardDone(context, cards.length);

    final card = cards[_cardIndex];

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      children: [
        // --- Progres sesi -------------------------------------------------
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_cardIndex + 1) / cards.length,
                  minHeight: 8,
                  backgroundColor: p.cardAlt,
                  valueColor: AlwaysStoppedAnimation<Color>(p.primary),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${_cardIndex + 1}/${cards.length}',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // --- Kartu (ketuk / swipe) ---------------------------------------
        SizedBox(
          height: 340,
          child: GestureDetector(
            onTap: () => setState(() => _flipped = !_flipped),
            onPanEnd: (details) {
              final speed = details.velocity.pixelsPerSecond.dx;
              if (speed < -250) _nextCard(cards.length);
              if (speed > 250) _previousCard();
            },
            child: _FlipCard(
              key: ValueKey(_cardIndex),
              question: card.question,
              answer: card.answer,
              flipped: _flipped,
              onFlip: () => setState(() => _flipped = !_flipped),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            _flipped ? 'Ketuk kartu untuk kembali ke pertanyaan' : 'Ketuk kartu untuk melihat jawaban',
            style: TextStyle(fontSize: 11, color: p.textFaint),
          ),
        ),
        const SizedBox(height: 20),

        // --- Navigasi ------------------------------------------------------
        Row(
          children: [
            Expanded(
              child: OutlineButton(
                label: 'Sebelumnya',
                icon: Icons.arrow_back_rounded,
                onPressed: _cardIndex == 0 ? null : _previousCard,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: _cardIndex == cards.length - 1 ? 'Selesai' : 'Berikutnya',
                icon: _cardIndex == cards.length - 1 ? Icons.check_rounded : Icons.arrow_forward_rounded,
                onPressed: () => _nextCard(cards.length),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFlashcardDone(BuildContext context, int total) {
    final p = context.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      children: [
        Center(child: PillTag(text: 'Flashcard', background: p.cardBg, foreground: p.primaryStrong, fontSize: 14)),
        const SizedBox(height: 28),
        CardBox(
          radius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 44),
          child: Column(
            children: [
              Icon(Icons.check_circle_outline_rounded, size: 62, color: p.primary),
              const SizedBox(height: 18),
              Text(
                'Sesi flashcard selesai!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.textPrimary),
              ),
              const SizedBox(height: 10),
              Text(
                'Kamu sudah menuntaskan $total kartu. Ulangi latihan untuk mengingat materi atau kembali ke materi.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: p.textMuted, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Ulangi latihan',
          icon: Icons.refresh_rounded,
          onPressed: () => setState(() {
            _cardIndex = 0;
            _flipped = false;
            _flashcardDone = false;
          }),
        ),
        const SizedBox(height: 10),
        OutlineButton(label: 'Kembali ke materi', onPressed: () => context.go('/courses/${widget.courseId}')),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Pilihan ganda
  // -------------------------------------------------------------------------
  Widget _buildMultipleChoice(BuildContext context) {
    final p = context.palette;
    final questions = AppData.quizQuestions;
    final quiz = ref.watch(quizProvider);
    final index = quiz.index.clamp(0, questions.length - 1);
    final question = questions[index];
    final isLast = index == questions.length - 1;
    final selected = quiz.selectedOption;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      children: [
        StepProgress(current: index + 1, total: questions.length),
        const SizedBox(height: 22),
        _CodeBlock(fileName: question.fileName, code: question.code),
        const SizedBox(height: 20),
        Text(
          question.question,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.textPrimary, height: 1.4),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < question.options.length; i++) ...[
          GestureDetector(
            onTap: () => ref.read(quizProvider.notifier).selectOption(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: selected == i ? p.cardAlt : p.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: selected == i ? p.primary : p.border, width: selected == i ? 1.5 : 1),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      question.options[i],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: selected == i ? FontWeight.w600 : FontWeight.w400,
                        color: selected == i ? p.primaryStrong : p.textBody,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected == i ? p.primary : Colors.transparent,
                      border: Border.all(color: selected == i ? p.primary : p.border),
                    ),
                    child: selected == i ? const Icon(Icons.check, size: 13, color: Colors.white) : null,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        PrimaryButton(
          label: isLast ? 'Selesai' : 'Selanjutnya',
          onPressed: selected == null
              ? null
              : () {
                  ref.read(quizProvider.notifier).nextQuestion(questions.length);
                  if (isLast) context.go('/courses/${widget.courseId}/quiz/result');
                },
        ),
      ],
    );
  }

  Widget _buildEssay(BuildContext context) {
    final p = context.palette;
    final questions = AppData.essayQuestions;
    final quiz = ref.watch(quizProvider);
    final index = quiz.index.clamp(0, questions.length - 1);
    final question = questions[index];
    final isLast = index == questions.length - 1;
    final saved = quiz.essayAnswers[index] ?? '';

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      children: [
        StepProgress(current: index + 1, total: questions.length),
        const SizedBox(height: 22),
        _CodeBlock(fileName: 'soal', code: question.code),
        const SizedBox(height: 20),
        Text(
          question.question,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.textPrimary, height: 1.4),
        ),
        const SizedBox(height: 16),
        Text('Jawabanmu', style: TextStyle(fontSize: 13, color: p.textMuted)),
        const SizedBox(height: 8),
        TextField(
          controller: _essay..text = saved,
          maxLines: 6,
          onChanged: (value) => ref.read(quizProvider.notifier).saveEssay(value),
          decoration: InputDecoration(
            filled: true,
            fillColor: p.surface,
            hintText: 'Tulis jawabanmu di sini...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.border),
            ),
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: isLast ? 'Selesai' : 'Simpan & lanjutkan',
          onPressed: saved.trim().isEmpty
              ? null
              : () {
                  ref.read(quizProvider.notifier).nextQuestion(questions.length);
                  if (isLast) context.go('/courses/${widget.courseId}/quiz/result');
                },
        ),
      ],
    );
  }
}

class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.fileName, required this.code});

  final String fileName;
  final String code;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.headerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.code_rounded, size: 15, color: p.primaryStrong),
              const SizedBox(width: 6),
              Text(
                fileName,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.primaryStrong),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            code,
            style: TextStyle(
              fontSize: 13,
              color: p.textBody,
              height: 1.55,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu flashcard dengan animasi balik 3D (ketuk untuk membalik).
class _FlipCard extends StatefulWidget {
  const _FlipCard({super.key, required this.question, required this.answer, required this.flipped, required this.onFlip});

  final String question;
  final String answer;
  final bool flipped;
  final VoidCallback onFlip;

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  late final Animation<double> _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);

  @override
  void initState() {
    super.initState();
    if (widget.flipped) _controller.value = 1;
  }

  @override
  void didUpdateWidget(_FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.flipped != oldWidget.flipped) {
      widget.flipped ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final t = _animation.value;
        final angle = t * 3.1415926535897932;
        final showBack = t >= 0.5;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle),
          child: showBack ? _face(context, isAnswer: true) : _face(context, isAnswer: false),
        );
      },
    );
  }

  Widget _face(BuildContext context, {required bool isAnswer}) {
    final p = context.palette;

    final faceBg = isAnswer ? p.primary : p.surface;
    final faceText = isAnswer ? Colors.white : p.textPrimary;
    final faceSub = isAnswer ? Colors.white70 : p.textFaint;
    // gunakan di bawah

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(isAnswer ? 3.1415926535897932 : 0),
      child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            color: faceBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isAnswer ? p.primary : p.border, width: 1.5),
            boxShadow: [
              BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6)),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Label muka kartu
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: isAnswer ? Colors.white.withValues(alpha: 0.2) : p.cardBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isAnswer ? Icons.lightbulb_rounded : Icons.help_outline_rounded,
                      size: 14,
                      color: isAnswer ? Colors.white : p.primaryStrong,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isAnswer ? 'Jawaban' : 'Pertanyaan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isAnswer ? Colors.white : p.primaryStrong,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Isi kartu
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Text(
                      isAnswer ? widget.answer : widget.question,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        height: 1.55,
                        color: faceText,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Hint balik
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isAnswer ? Icons.undo_rounded : Icons.touch_app_rounded,
                    size: 13,
                    color: isAnswer ? Colors.white70 : p.textFaint,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isAnswer ? 'Ketuk untuk kembali' : 'Ketuk untuk melihat jawaban',
                    style: TextStyle(fontSize: 11, color: faceSub),
                  ),
                ],
              ),
            ],
          ),
        ),
    );
  }
}




