import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    this.label,
    this.controller,
    this.hint,
    this.error,
    this.obscure = false,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.readOnly = false,
    this.onChanged,
    this.prefixIcon,
    this.suffix,
    this.showObscureToggle = false,
    this.onToggleObscure,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    this.autofocus = false,
  });

  final String? label;
  final TextEditingController? controller;
  final String? hint;
  final String? error;
  final bool obscure;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final bool readOnly;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool showObscureToggle;
  final VoidCallback? onToggleObscure;
  final EdgeInsets padding;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final borderColor = error != null ? p.danger : p.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: p.primary)),
          const SizedBox(height: 6),
        ],
        Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: 1),
          ),
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (prefixIcon != null) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(prefixIcon, size: 18, color: p.textMuted),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboardType,
                  maxLines: obscure ? 1 : maxLines,
                  minLines: minLines,
                  readOnly: readOnly,
                  autofocus: autofocus,
                  onChanged: onChanged,
                  cursorColor: p.primary,
                  style: TextStyle(fontSize: 14, color: p.textPrimary),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    hintText: error ?? hint,
                    hintStyle: TextStyle(fontSize: 13, color: error != null ? p.danger : p.textFaint),
                  ),
                ),
              ),
              if (showObscureToggle)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: GestureDetector(
                    onTap: onToggleObscure,
                    child: Icon(
                      obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 18,
                      color: p.primary,
                    ),
                  ),
                ),
              ?suffix,
            ],
          ),
        ),
      ],
    );
  }
}
