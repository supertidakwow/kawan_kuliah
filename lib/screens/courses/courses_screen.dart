import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/courses_provider.dart';
import '../../theme.dart';
import '../../widgets/buttons/outline_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/card_box.dart';
import '../../widgets/dialogs/app_dialogs.dart';
import '../../widgets/inputs/app_field.dart';
import '../../widgets/labels/info_label.dart';
import '../../widgets/navigation/blue_header.dart';

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  Future<void> _openAddDialog(BuildContext context, WidgetRef ref) async {
    final result = await showAppDialog<bool>(context, const _AddCourseForm());
    if (result == true && context.mounted) {
      await showSuccessDialog(context, title: 'Mata Kuliah Berhasil\nDitambahkan');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final courses = ref.watch(coursesProvider);

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const BlueHeader(title: 'ManajemenMatKul', showBack: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
              children: [
                if (courses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60),
                    child: Column(
                      children: [
                        Icon(Icons.menu_book_outlined, size: 48, color: p.textMuted),
                        const SizedBox(height: 12),
                        Text('Belum ada mata kuliah.', style: TextStyle(color: p.textMuted)),
                      ],
                    ),
                  ),
                for (final course in courses) ...[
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
                        const SizedBox(height: 12),
                        OutlineButton(
                          label: 'Detail',
                          height: 38,
                          onPressed: () => context.push('/courses/${course.id}'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                const SizedBox(height: 4),
                PrimaryButton(label: 'Tambah', onPressed: () => _openAddDialog(context, ref)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddCourseForm extends ConsumerStatefulWidget {
  const _AddCourseForm();

  @override
  ConsumerState<_AddCourseForm> createState() => _AddCourseFormState();
}

class _AddCourseFormState extends ConsumerState<_AddCourseForm> {
  final _name = TextEditingController();
  final _lecturer = TextEditingController();
  final _room = TextEditingController();
  final _sks = TextEditingController();
  final _schedule = TextEditingController();
  final _summary = TextEditingController();
  final Map<String, String?> _errors = <String, String?>{};

  @override
  void dispose() {
    _name.dispose();
    _lecturer.dispose();
    _room.dispose();
    _sks.dispose();
    _schedule.dispose();
    _summary.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _errors['name'] = _name.text.trim().isEmpty ? 'Nama Mata Kuliah Wajib Diisi' : null;
      _errors['lecturer'] = _lecturer.text.trim().isEmpty ? 'Nama Dosen Wajib Diisi' : null;
      _errors['room'] = _room.text.trim().isEmpty ? 'Kelas Wajib Diisi' : null;
      _errors['sks'] = (_sks.text.trim().isEmpty || int.tryParse(_sks.text.trim()) == null)
          ? 'Jumlah SKS Wajib Diisi'
          : null;
      _errors['schedule'] = _schedule.text.trim().isEmpty ? 'Hari dan Jam Wajib Diisi' : null;
      _errors['summary'] = _summary.text.trim().isEmpty ? 'Ringkasan Wajib Diisi' : null;
    });
    if (_errors.values.any((e) => e != null)) return;

    ref.read(coursesProvider.notifier).addCourse(
          courseName: _name.text.trim(),
          lecturerName: _lecturer.text.trim(),
          room: _room.text.trim(),
          sks: int.tryParse(_sks.text.trim()) ?? 0,
          schedule: _schedule.text.trim(),
          summary: _summary.text.trim(),
        );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tambah Mata Kuliah',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: p.textPrimary),
          ),
          const SizedBox(height: 16),
          AppField(label: 'Nama Mata Kuliah', controller: _name, error: _errors['name']),
          const SizedBox(height: 12),
          AppField(label: 'Nama Dosen Pengampu', controller: _lecturer, error: _errors['lecturer']),
          const SizedBox(height: 12),
          AppField(label: 'Kelas', controller: _room, error: _errors['room']),
          const SizedBox(height: 12),
          AppField(
            label: 'Jumlah SKS',
            controller: _sks,
            error: _errors['sks'],
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          AppField(label: 'Hari dan Jam', controller: _schedule, error: _errors['schedule']),
          const SizedBox(height: 12),
          AppField(label: 'Ringkasan', controller: _summary, error: _errors['summary'], maxLines: 3, minLines: 2),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(label: 'Batal', color: p.danger, onPressed: () => Navigator.pop(context, false)),
              ),
              const SizedBox(width: 12),
              Expanded(child: PrimaryButton(label: 'Tambah', onPressed: _submit)),
            ],
          ),
        ],
      ),
    );
  }
}
