import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/auth_provider.dart';
import '../../theme.dart';
import '../../widgets/buttons/link_text.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/inputs/app_field.dart';
import 'auth_page.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _university = TextEditingController();
  final _faculty = TextEditingController();
  final _major = TextEditingController();
  final _password = TextEditingController();
  final Map<String, String?> _errors = <String, String?>{};
  bool _hidePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _university.dispose();
    _faculty.dispose();
    _major.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _email.text.trim();
    setState(() {
      _errors['name'] = _name.text.trim().isEmpty ? 'Nama Wajib Diisi' : null;
      _errors['email'] = email.isEmpty
          ? 'Email Wajib Diisi'
          : (!email.contains('@') || !email.contains('.'))
              ? 'Format email tidak valid'
              : null;
      _errors['university'] = _university.text.trim().isEmpty ? 'Universitas Wajib Diisi' : null;
      _errors['faculty'] = _faculty.text.trim().isEmpty ? 'Fakultas Wajib Diisi' : null;
      _errors['major'] = _major.text.trim().isEmpty ? 'Program Studi Wajib Diisi' : null;
      _errors['password'] =
          _password.text.isEmpty ? 'Password Wajib Diisi' : (_password.text.length < 6 ? 'Password minimal 6 karakter' : null);
    });
    if (_errors.values.any((e) => e != null)) return;

    final first = _name.text.trim().split(RegExp(r'\s+')).first;
    ref.read(authProvider.notifier).register(
          name: _name.text.trim(),
          email: email,
          university: _university.text.trim(),
          faculty: _faculty.text.trim(),
          major: _major.text.trim(),
          nickname: first,
          semester: 1,
        );
    context.push('/verify-email', extra: email);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return AuthPage(
      showBack: true,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Icon(Icons.school_rounded, size: 44, color: Colors.white),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Buat Akun Baru',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'Bergabunglah bersama Kawan Kuliah dan mulai belajar bersama',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: Colors.white70, height: 1.4),
            ),
          ),
        ],
      ),
      children: [
        Text(
          'Data Diri',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.primaryStrong),
        ),
        const SizedBox(height: 4),
        Text(
          'Masukkan identitas dan kampus kamu',
          style: TextStyle(fontSize: 12.5, color: p.textMuted),
        ),
        const SizedBox(height: 18),
        AppField(label: 'Nama Lengkap', hint: 'Contoh : Arifan Dzaki', controller: _name, error: _errors['name']),
        const SizedBox(height: 12),
        AppField(
          label: 'Email',
          hint: 'Contoh : emailku@gmail.com',
          controller: _email,
          error: _errors['email'],
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        AppField(
          label: 'Universitas',
          hint: 'Contoh : Universitas Jember',
          controller: _university,
          error: _errors['university'],
        ),
        const SizedBox(height: 12),
        AppField(label: 'Fakultas', hint: 'Contoh : Ilmu Komputer', controller: _faculty, error: _errors['faculty']),
        const SizedBox(height: 12),
        AppField(
          label: 'Program Studi',
          hint: 'Contoh : Teknologi Informasi',
          controller: _major,
          error: _errors['major'],
        ),
        const SizedBox(height: 12),
        AppField(
          label: 'Password',
          hint: 'Contoh : password123',
          controller: _password,
          error: _errors['password'],
          obscure: _hidePassword,
          showObscureToggle: true,
          onToggleObscure: () => setState(() => _hidePassword = !_hidePassword),
        ),
        const SizedBox(height: 24),
        PrimaryButton(label: 'Daftar', onPressed: _submit),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Sudah Punya Akun? ', style: TextStyle(fontSize: 12, color: p.textBody)),
            LinkText(label: 'Masuk', onPressed: () => context.go('/login')),
          ],
        ),
      ],
    );
  }
}
