import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

class CourseStudyMenu extends StatelessWidget {
  const CourseStudyMenu({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.menu_book_outlined, color: p.primaryStrong),
        title: const Text('Alat belajar'),
        shape: const Border(),
        collapsedShape: const Border(),
        children: [
          for (final (label, icon, route) in const [
            ('Ringkasan', Icons.notes_rounded, 'summary'),
            ('Latihan Soal', Icons.edit_note_outlined, 'quiz'),
            ('Tanya AI', Icons.auto_awesome_outlined, 'chat'),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/courses/$courseId/$route'),
            ),
        ],
      ),
    );
  }
}
