import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/courses_provider.dart';
import '../../theme.dart';

import 'package:open_filex/open_filex.dart';

import '../../widgets/cards/card_box.dart';
import '../../widgets/dialogs/app_dialogs.dart';
import 'course_study_menu.dart';
import 'document_upload_card.dart';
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

  Future<void> _openDocument(Course course, CourseDocument document) async {
    final path = document.localPath;
    if (path == null) {
      context.push('/courses/${course.id}/document', extra: document.name);
      return;
    }
    try {
      final result = await OpenFilex.open(path);
      if (result.type == ResultType.done) return;
    } on Exception {
      // A document viewer may be unavailable on the device.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Dokumen tidak dapat dibuka. Periksa berkas dan aplikasi pembacanya.',
        ),
      ),
    );
  }

  Future<void> _deleteSelected(Course course) async {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih dokumen yang ingin dihapus terlebih dahulu.'),
        ),
      );
      return;
    }

    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus Dokumen',
      body: Text('Hapus ${_selected.length} dokumen dari mata kuliah ini?'),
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
              child: Center(
                child: Text(
                  'Mata kuliah tidak ditemukan.',
                  style: TextStyle(color: p.textMuted),
                ),
              ),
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
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${course.sks} SKS',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        course.schedule,
                        style: TextStyle(
                          color: p.primaryStrong,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        course.summary,
                        style: TextStyle(
                          fontSize: 13,
                          color: p.textBody,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const InfoLabel('Dosen', size: 11),
                                Text(
                                  course.lecturer,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: p.textBody,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const InfoLabel('Kelas', size: 11),
                                Text(
                                  course.classRoom,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: p.textBody,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                CourseStudyMenu(courseId: course.id),
                const SizedBox(height: 16),
                if (!_selecting)
                  DocumentUploadCard(
                    key: ValueKey(course.id),
                    onPicked: (document) {
                      ref
                          .read(coursesProvider.notifier)
                          .addDocument(course.id, document);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${document.name} ditambahkan.'),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Dokumen kuliah (${course.documents.length})',
                        style: context.txt.titleMedium,
                      ),
                    ),
                    if (course.documents.isNotEmpty)
                      TextButton(
                        onPressed: _toggleSelecting,
                        child: Text(_selecting ? 'Batal' : 'Kelola'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (course.documents.isEmpty)
                  Text(
                    'Belum ada dokumen yang diunggah.',
                    style: TextStyle(fontSize: 12, color: p.textMuted),
                  ),
                for (final document in course.documents)
                  _DocumentRow(
                    document: document,
                    selecting: _selecting,
                    selected: _selected.contains(document),
                    onTap: () {
                      if (_selecting) {
                        setState(() {
                          if (!_selected.remove(document)) {
                              _selected.add(document);
                            }
                        });
                      } else {
                        _openDocument(course, document);
                      }
                    },
                  ),
                if (_selecting)
                  TextButton.icon(
                    onPressed: _selected.isEmpty
                        ? null
                        : () => _deleteSelected(course),
                    icon: const Icon(Icons.delete_outline),
                    label: Text('Hapus dokumen (${_selected.length})'),
                  ),
                const SizedBox(height: 18),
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

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Image.asset(
        document.type == DocType.pdf
            ? 'assets/images/doc_pdf.png'
            : 'assets/images/doc_word.png',
        width: 28,
        height: 28,
      ),
      title: Text(document.name),
      selected: selecting && selected,
      selectedColor: p.primaryStrong,
      trailing: Icon(
        selecting
            ? (selected ? Icons.check_box : Icons.check_box_outline_blank)
            : Icons.chevron_right,
      ),
      onTap: onTap,
    );
  }
}
