import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/course.dart';
import '../../theme.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/surface_card.dart';

class DocumentUploadCard extends StatefulWidget {
  const DocumentUploadCard({super.key, required this.onPicked});

  final ValueChanged<CourseDocument> onPicked;

  @override
  State<DocumentUploadCard> createState() => _DocumentUploadCardState();
}

class _DocumentUploadCardState extends State<DocumentUploadCard> {
  bool _picking = false;
  String? _error;

  Future<void> _showUploadSheet() async {
    final shouldPick = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Unggah dokumen', style: sheetContext.txt.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Pilih berkas PDF atau Word dari perangkat Anda.',
                style: TextStyle(color: sheetContext.palette.textBody),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Buka berkas',
                icon: Icons.folder_open_outlined,
                onPressed: () => Navigator.pop(sheetContext, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (shouldPick == true && mounted) await _pickDocument();
  }

  Future<void> _pickDocument() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx'],
      );
      if (!mounted || file == null) return;
      final extension = file.extension?.toLowerCase();
      if (!const ['pdf', 'doc', 'docx'].contains(extension) ||
          file.path == null) {
        setState(
          () => _error = 'Pilih berkas PDF atau Word yang dapat dibaca.',
        );
        return;
      }
      widget.onPicked(
        CourseDocument(
          name: file.name,
          type: extension == 'pdf' ? DocType.pdf : DocType.word,
          localPath: file.path,
        ),
      );
    } on UnimplementedError {
      if (mounted) {
        setState(
          () => _error = 'Pemilih berkas belum tersedia. Jalankan ulang aplikasi setelah membangun ulang proyek.',
        );
      }
    } on Exception {
      if (mounted) {
        setState(() => _error = 'Berkas gagal dibaca. Silakan pilih kembali.');
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: p.cardBg,
                child: Icon(Icons.upload_file, color: p.primaryStrong),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Unggah dokumen', style: context.txt.titleMedium),
                    Text(
                      'PDF atau Word (.doc, .docx)',
                      style: TextStyle(color: p.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: _picking ? 'Memilih berkas…' : 'Pilih berkas',
            onPressed: _picking ? null : _showUploadSheet,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(_error!, style: TextStyle(color: p.danger)),
              ),
            ),
        ],
      ),
    );
  }
}
