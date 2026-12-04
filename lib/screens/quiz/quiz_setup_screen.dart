import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/content_provider.dart';
import '../../providers/courses_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../theme.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/navigation/blue_header.dart';

class QuizSetupScreen extends ConsumerStatefulWidget {
  const QuizSetupScreen({super.key, required this.courseId});

  final String courseId;

  @override
  ConsumerState<QuizSetupScreen> createState() => _QuizSetupScreenState();
}

class _QuizSetupScreenState extends ConsumerState<QuizSetupScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(quizProvider.notifier).reset());
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final materials = ref.watch(studyMaterialsProvider);
    final selected = ref.watch(quizProvider.select((s) => s.selectedMaterials));
    final course = ref.watch(courseByIdProvider(widget.courseId));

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
                  'Pilih materi',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: p.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  course == null
                      ? 'Pilih materi yang ingin kamu gunakan.'
                      : 'Pilih materi ${course.name} yang ingin kamu gunakan.',
                  style: TextStyle(fontSize: 13, color: p.textMuted, height: 1.45),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text('MATERI TERSEDIA', style: TextStyle(fontSize: 10, color: p.textMuted)),
                    const Spacer(),
                    Text('${materials.length} materi', style: TextStyle(fontSize: 10, color: p.textMuted)),
                  ],
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < materials.length; i++)
                  GestureDetector(
                    onTap: () => ref.read(quizProvider.notifier).toggleMaterial(i),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected.contains(i) ? p.cardAlt : p.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: selected.contains(i) ? p.primary : p.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected.contains(i) ? p.primary : p.cardBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              materials[i].code.replaceAll('MATERI ', ''),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: selected.contains(i) ? Colors.white : p.primaryStrong,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  materials[i].code,
                                  style: TextStyle(fontSize: 10, color: p.textMuted),
                                ),
                                Text(
                                  materials[i].title,
                                  style: TextStyle(fontSize: 14, color: p.textPrimary),
                                ),
                                Text(
                                  selected.contains(i) ? 'Dipilih' : materials[i].subtitle,
                                  style: TextStyle(fontSize: 10, color: p.textMuted),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected.contains(i) ? p.primary : Colors.transparent,
                              border: Border.all(color: selected.contains(i) ? p.primary : p.border),
                            ),
                            child: selected.contains(i)
                                ? const Icon(Icons.check, size: 17, color: Colors.white)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Pilih',
                  onPressed: selected.isEmpty ? null : () => context.push('/courses/${widget.courseId}/quiz/models'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
