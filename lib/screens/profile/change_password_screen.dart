import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/inputs/app_field.dart';
import '../../widgets/navigation/plain_header.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirmation = TextEditingController();
  String? _oldError;
  String? _newError;
  String? _confirmationError;
  bool _hide = true;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _oldError = _old.text.isEmpty ? 'Password Lama Wajib Diisi' : null;
      _newError = _new.text.isEmpty
          ? 'Password Baru Wajib Diisi'
          : (_new.text.length < 6 ? 'Password minimal 6 karakter' : null);
      _confirmationError = _confirmation.text.isEmpty
          ? 'Konfirmasi Password Wajib Diisi'
          : (_confirmation.text != _new.text ? 'Password tidak sama' : null);
    });
    if (_oldError != null || _newError != null || _confirmationError != null) return;

    context.push('/password-success', extra: true);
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
              children: [
                Text(
                  'Masukkan Password Baru Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.primaryStrong),
                ),
                const SizedBox(height: 24),
                AppField(
                  label: 'Password Lama',
                  controller: _old,
                  error: _oldError,
                  obscure: _hide,
                  showObscureToggle: true,
                  onToggleObscure: () => setState(() => _hide = !_hide),
                ),
                const SizedBox(height: 14),
                AppField(
                  label: 'Password Baru',
                  controller: _new,
                  error: _newError,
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
        ],
      ),
    );
  }
}
