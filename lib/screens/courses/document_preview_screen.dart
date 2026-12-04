import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/navigation/blue_header.dart';

class DocumentPreviewScreen extends StatelessWidget {
  const DocumentPreviewScreen({super.key, this.title = 'Laravel Installation'});

  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.surface,
      body: Column(
        children: [
          const BlueHeader(title: 'Preview Dokumen'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              children: [
                Text(
                  'Sejarah',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: p.textPrimary),
                ),
                const SizedBox(height: 6),
                Text('— — —', style: TextStyle(fontSize: 14, color: p.textMuted)),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _bullet(context, 'CERN: organisasi riset nuklir Eropa, lokasi Swiss'),
                          _bullet(context, 'Tim Berners-Lee, warga negara Inggris, anggota CERN'),
                          _bullet(context, 'Peneliti CERN berjumlah ribuan dan berasal dari negara berbeda-beda'),
                          _bullet(context, 'Peneliti CERN perlu saling berbagi ilmu dan dokumen'),
                          _bullet(context, 'Namun, sistem komputer yg dipakai berbeda-beda, dan berada di dalam jaringan berbeda'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset('assets/images/doc_page_sejarah.png', width: 120, fit: BoxFit.cover),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Divider(color: p.border),
                const SizedBox(height: 16),
                Text(
                  'Cara Kerja Aplikasi Web',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: p.textPrimary),
                ),
                const SizedBox(height: 6),
                Text('— — —', style: TextStyle(fontSize: 14, color: p.textMuted)),
                const SizedBox(height: 12),
                Text(
                  'Seperti apa wujud dari protokol HTTP?',
                  style: TextStyle(fontSize: 15, color: p.textBody, height: 1.5),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset('assets/images/doc_page_web.png', fit: BoxFit.contain),
                ),
                const SizedBox(height: 24),
                Text(
                  'Dokumen ini adalah pratinjau lokal dari "$title".',
                  style: TextStyle(fontSize: 12, color: p.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullet(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  '),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: context.palette.textBody, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
