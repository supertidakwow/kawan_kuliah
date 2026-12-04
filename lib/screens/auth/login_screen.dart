import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/auth_provider.dart';
import '../../theme.dart';
import '../../widgets/buttons/link_text.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/inputs/app_field.dart';
import 'auth_page.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController(text: 'muhammadalhadi2007@gmail.com');
  final _password = TextEditingController(text: 'alhadi123');
  String? _emailError;
  String? _passwordError;
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _emailError = email.isEmpty
          ? 'Email Wajib Diisi'
          : (!email.contains('@') || !email.contains('.'))
              ? 'Format email tidak valid'
              : null;
      _passwordError = password.isEmpty
          ? 'Password Wajib Diisi'
          : (password.length < 6 ? 'Password minimal 6 karakter' : null);
    });
    if (_emailError != null || _passwordError != null) return;

    ref.read(authProvider.notifier).login(email);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return AuthPage(
      showBack: true,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Image.asset('assets/images/illustration_login.png', width: 210)),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Kawan Kuliah',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70, letterSpacing: 0.4),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Selamat Datang Kembali!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'Masuk untuk melanjutkan perjalanan kuliahmu',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: Colors.white70, height: 1.4),
            ),
          ),
        ],
      ),
      children: [
        Text(
          'Masuk ke Akun',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.primaryStrong),
        ),
        const SizedBox(height: 4),
        Text(
          'Lengkapi data di bawah untuk masuk',
          style: TextStyle(fontSize: 12.5, color: p.textMuted),
        ),
        const SizedBox(height: 18),
        AppField(
          label: 'Email',
          hint: 'Masukkan Email Anda',
          controller: _email,
          error: _emailError,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        AppField(
          label: 'Password',
          hint: 'Masukkan Password',
          controller: _password,
          error: _passwordError,
          obscure: _hidePassword,
          showObscureToggle: true,
          onToggleObscure: () => setState(() => _hidePassword = !_hidePassword),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: LinkText(label: 'Lupa Password?', onPressed: () => context.push('/forgot-password')),
        ),
        const SizedBox(height: 18),
        PrimaryButton(label: 'Masuk', onPressed: _submit),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Tidak Punya Akun? ', style: TextStyle(fontSize: 12, color: p.textBody)),
            LinkText(label: 'Daftar Sekarang', onPressed: () => context.push('/register')),
          ],
        ),
      ],
    );
  }
}
