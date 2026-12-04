import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme.dart';

// Komponen reusable terpisah — diekspor agar `widgets/ui.dart` tetap
// menjadi satu pintu impor untuk semua widget.
export 'common.dart' show CircleIconButton, ListSectionHeader, TappableCard, InfoTile, StatTile;
export 'empty_state.dart' show EmptyState;
export 'feedback.dart' show FilterChipOption, StatusListTile, LoadingOverlay, AppNotice, NoticeType;

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

/// Header biru dengan judul putih (dipakai halaman bertumpuk & sebagian tab).
class BlueHeader extends StatelessWidget {
  const BlueHeader({
    super.key,
    required this.title,
    this.showBack = true,
    this.action,
    this.onBack,
  });

  final String title;
  final bool showBack;
  final Widget? action;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: p.primary,
        child: Column(
          children: [
            SizedBox(height: top),
            Divider(height: 1, thickness: 1, color: Colors.white.withValues(alpha: 0.25)),
            SizedBox(
              height: 52,
              child: Stack(
                children: [
                  if (showBack)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: onBack ?? () => Navigator.maybePop(context),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 26),
                        tooltip: 'Kembali',
                      ),
                    ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ),
                  ),
                  if (action != null) Align(alignment: Alignment.centerRight, child: action!),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header tanpa latar (judul biru) untuk halaman seperti Profile, FAQ, Tanya AI.
class PlainHeader extends StatelessWidget {
  const PlainHeader({super.key, required this.title, this.showBack = true, this.action});

  final String title;
  final bool showBack;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: SizedBox(
          height: 52,
          child: Stack(
            children: [
              if (showBack)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: p.primary, size: 26),
                    tooltip: 'Kembali',
                  ),
                ),
              Center(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: p.primary),
                ),
              ),
              if (action != null) Align(alignment: Alignment.centerRight, child: action!),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tombol
// ---------------------------------------------------------------------------

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color,
    this.height = 48,
    this.radius = 12,
    this.fontSize = 16,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final double height;
  final double radius;
  final double fontSize;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = onPressed != null;
    final bg = enabled ? (color ?? p.primary) : p.disabledBg;

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: enabled ? Colors.white : p.textMuted),
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: enabled ? Colors.white : p.textMuted,
          ),
        ),
      ],
    );

    return SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Tombol bergaris (Detail, FAQ, Pilih foto ...).
class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color,
    this.height = 44,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final double height;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tone = color ?? p.primary;

    return SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: tone, width: 1),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: tone),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: tone),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LinkText extends StatelessWidget {
  const LinkText({super.key, required this.label, this.onPressed, this.underline = true});

  final String label;
  final VoidCallback? onPressed;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onPressed,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: p.primaryStrong,
          decoration: underline ? TextDecoration.underline : TextDecoration.none,
          decorationColor: p.primaryStrong,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Input
// ---------------------------------------------------------------------------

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
              if (suffix != null) suffix!,
            ],
          ),
        ),
      ],
    );
  }
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 46,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? p.primary : p.track,
          borderRadius: BorderRadius.circular(13),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Kartu & label
// ---------------------------------------------------------------------------

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color, this.radius = 16, this.margin});

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final double radius;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.cardBg,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 14,
    this.margin,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final EdgeInsets? margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.textPrimary)),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Label kecil biru seperti "Hari dan Jam", "Dosen", "RINGKASAN".
class InfoLabel extends StatelessWidget {
  const InfoLabel(this.text, {super.key, this.size = 12, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text(
      text,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w600, color: color ?? p.primaryStrong),
    );
  }
}

class AvatarCircle extends StatelessWidget {
  const AvatarCircle({super.key, required this.size, this.showPhoto = false});

  final double size;
  final bool showPhoto;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (showPhoto) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: p.primary, width: 1.5)),
        child: ClipOval(
          child: Image.asset('assets/images/avatar.jpg', fit: BoxFit.cover, width: size, height: size),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle),
      child: Icon(Icons.person, size: size * 0.6, color: Colors.white),
    );
  }
}

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.name, this.size = 36});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: p.cardBg, shape: BoxShape.circle),
      child: Text(
        initialsOf(name),
        style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w600, color: p.primaryStrong),
      ),
    );
  }
}

class PillTag extends StatelessWidget {
  const PillTag({super.key, required this.text, this.background, this.foreground, this.fontSize = 12});

  final String text;
  final Color? background;
  final Color? foreground;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: background ?? p.cardAlt, borderRadius: BorderRadius.circular(8)),
      child: Text(
        text,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500, color: foreground ?? p.primaryStrong),
      ),
    );
  }
}

/// Tab pil "Jadwal / Statistik / Peringkat".
class TabPill extends StatelessWidget {
  const TabPill({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.primary : p.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: selected ? p.primary : p.primary.withValues(alpha: 0.55)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : p.primary,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Navigasi bawah
// ---------------------------------------------------------------------------

class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _labels = ['Home', 'Mata Kuliah', 'Forum', 'Profile'];
  static const _icons = [Icons.home_outlined, Icons.calendar_month_outlined, Icons.chat_bubble_outline, Icons.person_outline];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 12),
      child: SizedBox(
        height: 74,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / _labels.length;
            return Stack(
              children: [
                Positioned(
                  top: 0,
                  left: index * itemWidth + itemWidth / 2 - 27,
                  child: Container(
                    width: 54,
                    height: 18,
                    decoration: BoxDecoration(
                      color: p.navBg,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 64,
                  child: Container(
                    decoration: BoxDecoration(color: p.navBg, borderRadius: BorderRadius.circular(32)),
                    child: Row(
                      children: [
                        for (var i = 0; i < _labels.length; i++)
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(32),
                              onTap: () => onTap(i),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _icons[i],
                                    size: 24,
                                    color: i == index ? Colors.white : Colors.white.withValues(alpha: 0.78),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _labels[i],
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: i == index ? FontWeight.w600 : FontWeight.w400,
                                      color: i == index ? Colors.white : Colors.white.withValues(alpha: 0.78),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dialog
// ---------------------------------------------------------------------------

Future<T?> showAppDialog<T>(BuildContext context, Widget child) {
  final p = context.palette;
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (context) => Dialog(
      backgroundColor: p.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    ),
  );
}

/// Dialog sukses dengan ikon centang biru.
Future<void> showSuccessDialog(
  BuildContext context, {
  required String title,
  String buttonLabel = 'Kembali ke Menu Awal',
  VoidCallback? onDone,
}) async {
  final p = context.palette;
  await showAppDialog<void>(
    context,
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_circle_outline_rounded, size: 64, color: p.primary),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.textPrimary),
        ),
        const SizedBox(height: 20),
        PrimaryButton(label: buttonLabel, onPressed: () => Navigator.pop(context)),
      ],
    ),
  );
  onDone?.call();
}

/// Dialog konfirmasi dua tombol (Batal merah + aksi biru).
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required Widget body,
  String cancelLabel = 'Batal',
  String confirmLabel = 'Konfirmasi',
}) {
  final p = context.palette;
  return showAppDialog<bool>(
    context,
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.textPrimary)),
        const SizedBox(height: 16),
        body,
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: cancelLabel,
                color: p.danger,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(label: confirmLabel, onPressed: () => Navigator.pop(context, true)),
            ),
          ],
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Lain-lain
// ---------------------------------------------------------------------------

/// Lingkaran skor untuk halaman hasil latihan.
class ScoreRing extends StatelessWidget {
  const ScoreRing({super.key, required this.score, this.size = 150});

  final int score;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(progress: score / 100, color: p.primaryStrong, track: p.track),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                score.toString(),
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: p.primaryStrong, height: 1),
              ),
              const SizedBox(height: 2),
              Text('dari 100', style: TextStyle(fontSize: 12, color: p.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color, required this.track});

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.1;
    final rect = Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: (size.width - stroke) / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress.clamp(0.0, 1.0), false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color || oldDelegate.track != track;
}

/// Bar progres tipis untuk "1 / 3 soal".
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: current / total,
              minHeight: 15,
              backgroundColor: p.cardAlt,
              valueColor: AlwaysStoppedAnimation<Color>(p.primary),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$current / $total soal',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.textPrimary),
        ),
      ],
    );
  }
}

/// Bar chart sederhana (tanpa package tambahan) untuk halaman statistik.
class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({
    super.key,
    required this.values,
    required this.labels,
    required this.maxValue,
    this.height = 120,
    this.showValue = false,
    this.valueSuffix = '',
  });

  final List<int> values;
  final List<String> labels;
  final int maxValue;
  final double height;
  final bool showValue;
  final String valueSuffix;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: height + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < values.length; i++)
            Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (showValue)
                  Text(
                    values[i].toString() + valueSuffix,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.textPrimary),
                  ),
                if (showValue) const SizedBox(height: 6),
                Container(
                  width: 26,
                  height: math.max(18.0, height * values[i] / maxValue),
                  decoration: BoxDecoration(color: p.primaryStrong, borderRadius: BorderRadius.circular(4)),
                ),
                const SizedBox(height: 8),
                Text(labels[i], style: TextStyle(fontSize: 11, color: p.textBody)),
              ],
            ),
        ],
      ),
    );
  }
}


