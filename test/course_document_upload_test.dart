import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kawan_kuliah/screens/courses/course_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

final class _WordDocument extends PlatformFile {
  @override
  String get name => 'Materi.docx';
  @override
  Uri get uri => Uri.file('/example/Materi.docx');
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Picker extends FilePickerPlatform {
  bool canceled = true;
  bool unavailable = false;
  int calls = 0;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    calls++;
    if (unavailable) {
      throw UnimplementedError('pickFile() has not been implemented.');
    }
    expect(type, FileType.custom);
    expect(allowedExtensions, ['pdf', 'doc', 'docx']);
    return canceled ? null : _WordDocument();
  }
}

void main() {
  testWidgets('Missing native picker shows an error and allows retry', (
    tester,
  ) async {
    final previous = FilePickerPlatform.instance;
    final picker = _Picker()..unavailable = true;
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = previous);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CourseDetailScreen(courseId: 'c1')),
      ),
    );
    await tester.ensureVisible(find.text('Pilih berkas'));
    await tester.tap(find.text('Pilih berkas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka berkas'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Pemilih berkas belum tersedia'),
      findsOneWidget,
    );
    expect(find.text('Pilih berkas'), findsOneWidget);
  });

  testWidgets('Study tools appear together when the menu is opened', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CourseDetailScreen(courseId: 'c1')),
      ),
    );
    final menu = find.text('Alat belajar');
    await tester.ensureVisible(menu);
    expect(find.text('Latihan Soal'), findsNothing);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    for (final label in ['Ringkasan', 'Latihan Soal', 'Tanya AI']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan'), findsNothing);
  });

  testWidgets('Canceling keeps the list intact and picking adds the document', (
    tester,
  ) async {
    final previous = FilePickerPlatform.instance;
    final picker = _Picker();
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = previous);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CourseDetailScreen(courseId: 'c1')),
      ),
    );
    final button = find.text('Pilih berkas');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Buka berkas'), findsOneWidget);
    expect(picker.calls, 0);
    await tester.tap(find.text('Buka berkas'));
    await tester.pumpAndSettle();
    expect(find.text('Materi.docx'), findsNothing);
    expect(picker.calls, 1);

    picker.canceled = false;
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka berkas'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Materi.docx'), 140);
    expect(find.text('Materi.docx'), findsOneWidget);
  });
}
