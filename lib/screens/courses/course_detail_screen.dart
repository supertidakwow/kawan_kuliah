import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/courses_provider.dart';
import '../../theme.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/card_box.dart';
import '../../widgets/dialogs/app_dialogs.dart';
import '../../widgets/inputs/app_field.dart';
import '../../widgets/labels/info_label.dart';
import '../../widgets/navigation/blue_header.dart';

class CourseDetailScreen extends ConsumerStatefulWidget {
  const CourseDetailScreen({super.key, required this.courseId});

  final String courseId;

  @override
  ConsumerState<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends ConsumerState<CourseDetailScreen> {
  bool _selecting = false;
  final Set<CourseDocument> _selected = <CourseDocument>{};

  void _toggleSelecting() {
    setState(() {
      _selecting = !_selecting;
      _selected.clear();
    });
  }

  Future<void> _addDocument(Course course) async {
    final controller = TextEditingController();
    String? error;
    final added = await showAppDialog<bool>(
      context,
      StatefulBuilder(
        builder: (context, setDialogState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tambah Dokumen',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: context.palette.textPrimary),
            ),
            const SizedBox(height: 16),
            AppField(
              label: 'Nama Dokumen',
              controller: controller,
              error: error,
              suffix: const Icon(Icons.add_rounded, size: 18),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Batal',
                    color: context.palette.danger,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: 'Tambah',
                    onPressed: () {
                      if (controller.text.trim().isEmpty) {
                        setDialogState(() => error = 'Nama Dokumen Wajib Diisi');
                        return;
                      }
                      Navigator.pop(context, true);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (added == true && mounted) {
      final name = controller.text.trim();
      final lower = name.toLowerCase();
      final type = lower.endsWith('.docx') || lower.endsWith('.doc') ? DocType.word : DocType.pdf;
      ref.read(coursesProvider.notifier).addDocument(course.id, CourseDocument(name: name, type: type));
      if (!mounted) return;
      await showSuccessDialog(context, title: 'Dokumen Berhasil\nDitambahkan');
    }
  }

  Future<void> _deleteSelected(Course course) async {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih dokumen yang ingin dihapus terlebih dahulu.')),
      );
      return;
    }
    final first = _selected.first.name;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus Dokumen',
      body: AppField(label: 'Nama Dokumen', hint: first, readOnly: true),
    );
    if (confirmed != true || !mounted) return;

    ref.read(coursesProvider.notifier).removeDocuments(course.id, _selected);
    setState(() {
      _selected.clear();
      _selecting = false;
    });
    if (!mounted) return;
    await showSuccessDialog(context, title: 'Dokumen Berhasil Dihapus');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final course = ref.watch(courseByIdProvider(widget.courseId));

    if (course == null) {
      return Scaffold(
        backgroundColor: p.pageBg,
        body: Column(
          children: [
            const BlueHeader(title: 'Detail Mata Kuliah'),
            Expanded(
              child: Center(child: Text('Mata kuliah tidak ditemukan.', style: TextStyle(color: p.textMuted))),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const BlueHeader(title: 'Detail Mata Kuliah'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              course.name,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.textPrimary),
                            ),
                          ),
                          Text(
                            '${course.sks} SKS',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.textPrimary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const InfoLabel('RINGKASAN', size: 11),
                      const SizedBox(height: 2),
                      Text(course.summary, style: TextStyle(fontSize: 13, color: p.textBody, height: 1.45)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const InfoLabel('Dosen', size: 11),
                                Text(course.lecturer, style: TextStyle(fontSize: 12, color: p.textBody)),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const InfoLabel('Kelas', size: 11),
                                Text(course.classRoom, style: TextStyle(fontSize: 12, color: p.textBody)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Dokumen Yang Telah Di Upload',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.textPrimary),
                ),
                const SizedBox(height: 10),
                if (course.documents.isEmpty)
                  Text('Belum ada dokumen yang diunggah.', style: TextStyle(fontSize: 12, color: p.textMuted)),
                for (final document in course.documents)
                  _DocumentRow(
                    document: document,
                    selecting: _selecting,
                    selected: _selected.contains(document),
                    onTap: () {
                      if (_selecting) {
                        setState(() {
                          if (!_selected.remove(document)) _selected.add(document);
                        });
                      } else {
                        context.push('/courses/${course.id}/document', extra: document.name);
                      }
                    },
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: _selecting ? 'Batal' : 'Hapus',
                        color: p.danger,
                        onPressed: _toggleSelecting,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: _selecting ? 'Hapus' : 'Upload',
                        onPressed: _selecting ? () => _deleteSelected(course) : () => _addDocument(course),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.menu_book_outlined,
                        label: 'Ringkasan',
                        onTap: () => context.push('/courses/${course.id}/summary'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.edit_note_outlined,
                        label: 'Latihan Soal',
                        onTap: () => context.push('/courses/${course.id}/quiz'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.auto_awesome_outlined,
                        label: 'Tanya AI',
                        onTap: () => context.push('/courses/${course.id}/chat'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.document,
    required this.selecting,
    required this.selected,
    required this.onTap,
  });

  final CourseDocument document;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(color: p.cardBg, borderRadius: BorderRadius.circular(8)),
        child: Row(
          children: [
            Expanded(
              child: Text(document.name, style: TextStyle(fontSize: 13, color: p.textPrimary)),
            ),
            if (selecting)
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: selected ? p.primary : p.surface,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: selected ? p.primary : p.textMuted),
                ),
                child: selected ? const Icon(Icons.check, size: 15, color: Colors.white) : null,
              )
            else
              Image.asset(
                document.type == DocType.pdf ? 'assets/images/doc_pdf.png' : 'assets/images/doc_word.png',
                width: 22,
                height: 22,
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: p.primary, borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Icon(icon, size: 24, color: Colors.white),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
