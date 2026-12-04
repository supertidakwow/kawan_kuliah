import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/buttons/link_text.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/inputs/app_field.dart';
import '../../widgets/navigation/plain_header.dart';
import 'auth_page.dart';

export 'login_screen.dart' show LoginScreen;
export 'register_screen.dart' show RegisterScreen;

class EmailVerifyScreen extends ConsumerStatefulWidget {
  const EmailVerifyScreen({super.key, this.email = 'muhammadalhadi2007@gmail.com'});

  final String email;

  @override
  ConsumerState<EmailVerifyScreen> createState() => _EmailVerifyScreenState();
}

class _EmailVerifyScreenState extends ConsumerState<EmailVerifyScreen> {
  late final TextEditingController _email = TextEditingController(text: widget.email);
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    final value = _email.text.trim();
    setState(() => _error = value.isEmpty ? 'Email Wajib Diisi' : null);
    if (_error != null) return;
    context.push('/otp', extra: value);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return AuthPage(
      children: [
        const SizedBox(height: 8),
        Center(child: Image.asset('assets/images/illustration_email.png', width: 290)),
        const SizedBox(height: 8),
        Text(
          'Masukkan Email Verifikasi',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.primaryStrong),
        ),
        const SizedBox(height: 20),
        AppField(label: 'Email', controller: _email, error: _error, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 18),
        PrimaryButton(label: 'Kirim OTP', onPressed: _send),
      ],
    );
  }
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.email, this.onVerified});

  final String email;
  final VoidCallback? onVerified;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String _code = '';
  String? _error;

  void _verify() {
    if (_code.length != 6) {
      setState(() => _error = 'Kode OTP belum lengkap');
      return;
    }
    if (widget.onVerified != null) {
      widget.onVerified!();
      return;
    }
    context.push('/register-success');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return AuthPage(
      children: [
        const SizedBox(height: 8),
        Center(child: Image.asset('assets/images/illustration_otp.png', width: 290)),
        const SizedBox(height: 8),
        Text(
          'Masukkan Kode OTP',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.primaryStrong),
        ),
        const SizedBox(height: 4),
        Text(
          'Kode Dikirim Ke Email:\n${widget.email}',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: p.textMuted, height: 1.4),
        ),
        const SizedBox(height: 20),
        Center(
          child: OtpInput(
            length: 6,
            onChanged: (value) => setState(() {
              _code = value;
              _error = null;
            }),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: p.danger)),
        ],
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Kirim Ulang Kode : ', style: TextStyle(fontSize: 12, color: p.textMuted)),
            LinkText(label: 'Kirim', onPressed: () {}, underline: false),
          ],
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Verifikasi', onPressed: _verify),
      ],
    );
  }
}

class OtpInput extends StatefulWidget {
  const OtpInput({super.key, required this.length, required this.onChanged});

  final int length;
  final ValueChanged<String> onChanged;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final digits = _controller.text.split('');

    return GestureDetector(
      onTap: () => _focus.requestFocus(),
      child: SizedBox(
        width: 40.0 * widget.length + 8.0 * (widget.length - 1),
        height: 52,
        child: Stack(
          children: [
            Row(
              children: [
                for (var i = 0; i < widget.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Container(
                    width: 40,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: i < digits.length ? p.primary : p.border),
                    ),
                    child: Text(
                      i < digits.length ? digits[i] : '',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.primaryStrong),
                    ),
                  ),
                ],
              ],
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  keyboardType: TextInputType.number,
                  maxLength: widget.length,
                  autofocus: true,
                  onChanged: (value) {
                    setState(() {});
                    widget.onChanged(value);
                  },
                  decoration: const InputDecoration(counterText: '', border: InputBorder.none),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, required this.title, required this.buttonLabel, required this.onPressed});

  final String title;
  final String buttonLabel;
  final void Function(BuildContext context) onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.pageBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.primaryStrong, height: 1.4),
              ),
              const SizedBox(height: 36),
              Icon(Icons.check_circle_outline_rounded, size: 110, color: p.primary),
              const SizedBox(height: 40),
              PrimaryButton(label: buttonLabel, onPressed: () => onPressed(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterSuccessScreen extends StatelessWidget {
  const RegisterSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SuccessScreen(
      title: 'Selamat Akun Anda\nBerhasil Terdaftar',
      buttonLabel: 'Kembali Ke Login',
      onPressed: (context) => context.go('/login'),
    );
  }
}

class PasswordSuccessScreen extends StatelessWidget {
  const PasswordSuccessScreen({super.key, this.fromProfile = false});

  final bool fromProfile;

  @override
  Widget build(BuildContext context) {
    return SuccessScreen(
      title: 'Password Anda\nBerhasil Di Perbarui',
      buttonLabel: fromProfile ? 'Kembali Ke Profil' : 'Kembali Ke Login',
      onPressed: (context) => context.go(fromProfile ? '/profile' : '/login'),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController(text: 'muhammadalhadi2007@gmail.com');
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    final value = _email.text.trim();
    setState(() => _error = value.isEmpty ? 'Email Wajib Diisi' : null);
    if (_error != null) return;
    context.push('/reset-otp', extra: value);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const PlainHeader(title: 'Reset Password'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    'Masukkan Email Verifikasi',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.primaryStrong),
                  ),
                  const SizedBox(height: 20),
                  AppField(label: 'Email', controller: _email, error: _error, keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 16),
                  PrimaryButton(label: 'Kirim OTP', onPressed: _send),
                  const SizedBox(height: 18),
                  Center(
                    child: LinkText(
                      label: '← Kembali ke Halaman Masuk',
                      underline: false,
                      onPressed: () => context.go('/login'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResetOtpScreen extends StatefulWidget {
  const ResetOtpScreen({super.key, this.email = 'muhammadalhadi2007@gmail.com', this.fromProfile = false});

  final String email;
  final bool fromProfile;

  @override
  State<ResetOtpScreen> createState() => _ResetOtpScreenState();
}

class _ResetOtpScreenState extends State<ResetOtpScreen> {
  String _code = '';
  String? _error;

  void _verify() {
    if (_code.length != 5) {
      setState(() => _error = 'Kode OTP belum lengkap');
      return;
    }
    context.push('/new-password', extra: widget.fromProfile);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const PlainHeader(title: 'Reset Password'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    'Masukkan Kode OTP',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.primaryStrong),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kode Dikirim Ke Email:\n${widget.email}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: p.textMuted, height: 1.4),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: OtpInput(
                      length: 5,
                      onChanged: (value) => setState(() {
                        _code = value;
                        _error = null;
                      }),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: p.danger)),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Kirim Ulang Kode : ', style: TextStyle(fontSize: 12, color: p.textMuted)),
                      LinkText(label: 'Kirim', onPressed: () {}, underline: false),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(label: 'Verifikasi', onPressed: _verify),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key, this.fromProfile = false});

  final bool fromProfile;

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _passwordError;
  String? _confirmationError;
  bool _hide = true;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _passwordError = _password.text.isEmpty
          ? 'Password Baru Wajib Diisi'
          : (_password.text.length < 6 ? 'Password minimal 6 karakter' : null);
      _confirmationError = _confirmation.text.isEmpty
          ? 'Konfirmasi Password Wajib Diisi'
          : (_confirmation.text != _password.text ? 'Password tidak sama' : null);
    });
    if (_passwordError != null || _confirmationError != null) return;

    context.push('/password-success', extra: widget.fromProfile);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.pageBg,
      body: Column(
        children: [
          const PlainHeader(title: 'Reset Password'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    'Masukkan Password Baru Anda',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.primaryStrong),
                  ),
                  const SizedBox(height: 24),
                  AppField(
                    label: 'Password Baru',
                    controller: _password,
                    error: _passwordError,
                    obscure: _hide,
                    showObscureToggle: true,
                    onToggleObscure: () => setState(() => _hide = !_hide),
                  ),
                  const SizedBox(height: 14),
                  AppField(
                    label: 'Konfirmasi Password Baru',
                    controller: _confirmation,
                    error: _confirmationError,
                    obscure: _hide,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(label: 'Ubah Password', onPressed: _submit),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


