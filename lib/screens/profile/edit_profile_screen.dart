import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/auth_provider.dart';
import '../../theme.dart';
import '../../widgets/avatars/avatar_circle.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/inputs/app_field.dart';
import '../../widgets/navigation/plain_header.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _nickname;
  late int _semester;
  bool _hasPhoto = true;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _name = TextEditingController(text: user.name);
    _nickname = TextEditingController(text: user.nickname);
    _semester = user.semester;
    _hasPhoto = user.hasPhoto;
  }

  @override
  void dispose() {
    _name.dispose();
    _nickname.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _nameError = _name.text.trim().isEmpty ? 'Nama Lengkap Wajib Diisi' : null);
    if (_nameError != null) return;

    ref.read(authProvider.notifier).updateProfile(
          fullName: _name.text.trim(),
          nick: _nickname.text.trim(),
          semester: _semester,
          photo: _hasPhoto,
        );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.softBg,
      body: Column(
        children: [
          const PlainHeader(title: 'Edit Profile'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              children: [
                Center(child: AvatarCircle(size: 96, showPhoto: _hasPhoto)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _hasPhoto = true),
                      icon: const Icon(Icons.photo_outlined, size: 17),
                      label: const Text('Pilih foto'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.primary,
                        side: BorderSide(color: p.primary),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _hasPhoto = false),
                      icon: const Icon(Icons.delete_outline_rounded, size: 17),
                      label: const Text('Hapus'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.danger,
                        side: BorderSide(color: p.danger),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text('Format: JPG, PNG', style: TextStyle(fontSize: 10, color: p.textMuted)),
                ),
                const SizedBox(height: 20),
                AppField(label: 'Nama Lengkap', controller: _name, error: _nameError),
                const SizedBox(height: 12),
                AppField(label: 'Nickname (Optional)', controller: _nickname),
                const SizedBox(height: 16),
                Text('Semester Berjalan', style: TextStyle(fontSize: 12, color: p.primaryStrong)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(10)),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 1; i <= 8; i++)
                        GestureDetector(
                          onTap: () => setState(() => _semester = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: _semester == i ? p.primary : p.cardAlt,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _semester == i ? p.primary : p.border),
                            ),
                            child: Text(
                              'Semester $i',
                              style: TextStyle(
                                fontSize: 12,
                                color: _semester == i ? Colors.white : p.textBody,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                PrimaryButton(label: 'Simpan', onPressed: _save),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
