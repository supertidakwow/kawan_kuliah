import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/courses_provider.dart';
import '../../providers/forum_provider.dart';
import '../../theme.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/dialogs/app_dialogs.dart';
import '../../widgets/inputs/app_field.dart';
import '../../widgets/navigation/blue_header.dart';

class AddThreadScreen extends ConsumerStatefulWidget {
  const AddThreadScreen({super.key});

  @override
  ConsumerState<AddThreadScreen> createState() => _AddThreadScreenState();
}

class _AddThreadScreenState extends ConsumerState<AddThreadScreen> {
  final _title = TextEditingController();
  final _problem = TextEditingController();
  String? _course;
  String? _titleError;
  String? _courseError;
  String? _problemError;

  @override
  void dispose() {
    _title.dispose();
    _problem.dispose();
    super.dispose();
  }

  Future<void> _pickCourse(List<String> courses) async {
    final value = await showAppDialog<String>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pilih Mata Kuliah',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: context.palette.textPrimary),
          ),
          const SizedBox(height: 12),
          for (final course in courses)
            InkWell(
              onTap: () => Navigator.pop(context, course),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(course, style: TextStyle(fontSize: 14, color: context.palette.textBody)),
              ),
            ),
        ],
      ),
    );
    if (value != null) {
      setState(() {
        _course = value;
        _courseError = null;
      });
    }
  }

  Future<void> _submit() async {
    setState(() {
      _titleError = _title.text.trim().isEmpty ? 'Judul Wajib Diisi' : null;
      _courseError = _course == null ? 'Mata Kuliah Wajib Dipilih' : null;
      _problemError = _problem.text.trim().isEmpty ? 'Permasalahan Wajib Diisi' : null;
    });
    if (_titleError != null || _courseError != null || _problemError != null) return;

    ref.read(forumProvider.notifier).addThread(
          title: _title.text.trim(),
          courseName: _course!,
          body: _problem.text.trim(),
        );
    if (!mounted) return;
    context.pop();
    await showSuccessDialog(context, title: 'Thread Berhasil\nDitambahkan');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final courseNames = ref.watch(coursesProvider).map((course) => course.name).toList();
    final options = courseNames.isEmpty ? ['Kalkulus II', 'Struktur Data'] : courseNames;

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const BlueHeader(title: 'Tambah Forum'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                AppField(label: 'Judul', controller: _title, hint: '...', error: _titleError),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () => _pickCourse(options),
                  child: AbsorbPointer(
                    child: AppField(
                      label: 'Mata Kuliah',
                      hint: _course ?? '...',
                      error: _courseError,
                      suffix: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: p.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                AppField(
                  label: 'Permasalahan',
                  controller: _problem,
                  hint: '...',
                  error: _problemError,
                  maxLines: 6,
                  minLines: 5,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Maks. 1.000 karakter',
                    style: TextStyle(fontSize: 10, color: p.textFaint),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 15, color: p.textMuted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Ceritakan kendalamu dengan jelas dan gunakan bahasa yang sopan, ya.',
                        style: TextStyle(fontSize: 11, color: p.textMuted, height: 1.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: '+  Tambah thread', onPressed: _submit),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
