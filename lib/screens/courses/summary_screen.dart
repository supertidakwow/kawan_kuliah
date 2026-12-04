import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock_data.dart';
import '../../providers/content_provider.dart';
import '../../providers/courses_provider.dart';
import '../../theme.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/navigation/blue_header.dart';

class SummaryScreen extends ConsumerStatefulWidget {
  const SummaryScreen({super.key, required this.courseId});

  final String courseId;

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen> {
  final Set<int> _selected = <int>{0};
  bool _showSummary = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final materials = ref.watch(studyMaterialsProvider);
    final course = ref.watch(courseByIdProvider(widget.courseId));

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const BlueHeader(title: 'Ringkasan'),
          Expanded(
            child: _showSummary
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                    children: [
                      Text(
                        'Ringkasan Pengembangan web',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.textPrimary),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: p.textPrimary),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Ringkasan Materi 1 & 2',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.textPrimary),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              AppData.ringkasanText,
                              textAlign: TextAlign.justify,
                              style: TextStyle(fontSize: 14, height: 1.7, color: p.textBody),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                    children: [
                      Text(
                        'Pilih materi',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: p.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        course == null
                            ? 'Pilih materi yang ingin kamu ringkas.'
                            : 'Pilih materi ${course.name} yang ingin kamu ringkas.',
                        style: TextStyle(fontSize: 13, color: p.textMuted, height: 1.45),
                      ),
                      const SizedBox(height: 20),
                      for (var i = 0; i < materials.length; i++)
                        GestureDetector(
                          onTap: () => setState(() {
                            if (!_selected.remove(i)) _selected.add(i);
                          }),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: p.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: _selected.contains(i) ? Border.all(color: p.primary) : null,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        materials[i].title,
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.textPrimary),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _selected.contains(i) ? 'Dipilih' : materials[i].subtitle,
                                        style: TextStyle(fontSize: 11, color: p.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _selected.contains(i) ? p.primary : p.surface,
                                    border: Border.all(color: p.primary),
                                  ),
                                  child: _selected.contains(i)
                                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: 'Ringkas',
                        onPressed: _selected.isEmpty ? null : () => setState(() => _showSummary = true),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
