import 'package:flutter/material.dart';

import '../core/theme.dart';

// Reusable building blocks that mirror the Figma components
// (Button, Input, Segmented, Top Bar, Chip, Avatar, icon tiles, cards).

enum BtnStyle { primary, tonal, outline, dark, accent, danger }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final BtnStyle style;
  final bool small;
  final IconData? icon;
  final bool expand;

  const AppButton(this.label, {super.key, this.onPressed, this.style = BtnStyle.primary, this.small = false, this.icon, this.expand = true});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    BorderSide side = BorderSide.none;
    switch (style) {
      case BtnStyle.primary:
        bg = AppColors.primary;
        fg = Colors.white;
        break;
      case BtnStyle.tonal:
        bg = AppColors.primarySoft;
        fg = AppColors.primary;
        break;
      case BtnStyle.outline:
        bg = Colors.white;
        fg = AppColors.text;
        side = const BorderSide(color: AppColors.border, width: 1.4);
        break;
      case BtnStyle.dark:
        bg = AppColors.navy;
        fg = Colors.white;
        break;
      case BtnStyle.accent:
        bg = AppColors.accent;
        fg = AppColors.navy;
        break;
      case BtnStyle.danger:
        bg = AppColors.dangerSoft;
        fg = AppColors.dangerText;
        break;
    }
    final disabled = onPressed == null;
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: small ? 18 : 20, color: fg), SizedBox(width: small ? 6 : 8)],
        Flexible(
          child: Text(label,
              overflow: TextOverflow.ellipsis,
              style: (small ? T.labelStrong : T.bodyStrong).copyWith(color: fg, fontWeight: FontWeight.w700, fontSize: small ? 13 : 16)),
        ),
      ],
    );
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(small ? 12 : 14), side: side),
        child: InkWell(
          borderRadius: BorderRadius.circular(small ? 12 : 14),
          onTap: onPressed,
          child: Container(
            height: small ? 40 : 52,
            padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

class AppInput extends StatelessWidget {
  final String label;
  final String? initial;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboard;
  final TextEditingController? controller;
  final String? hint;
  final Widget? trailing;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  const AppInput(this.label,
      {super.key, this.initial, this.icon, this.obscure = false, this.keyboard, this.controller, this.hint, this.trailing, this.onChanged, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, double w) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: T.label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initial : null,
          obscureText: obscure,
          obscuringCharacter: '•',
          keyboardType: keyboard,
          onChanged: onChanged,
          enabled: enabled,
          style: T.body.copyWith(fontSize: 16),
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            hintText: hint,
            hintStyle: T.body.copyWith(color: AppColors.textMuted),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            prefixIcon: icon == null ? null : Icon(icon, size: 20, color: AppColors.textMuted),
            suffixIcon: trailing,
            enabledBorder: border(AppColors.border, 1.2),
            disabledBorder: border(AppColors.border, 1.2),
            focusedBorder: border(AppColors.primary, 1.8),
            border: border(AppColors.border, 1.2),
          ),
        ),
      ],
    );
  }
}

/// Two-option switch (Passenger / Conductor, Cash / Card).
class Segmented extends StatelessWidget {
  final List<String> options;
  final int index;
  final ValueChanged<int> onChanged;

  const Segmented({super.key, required this.options, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFE9EDF5), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: i == index ? [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 6, offset: const Offset(0, 2))] : null,
                  ),
                  child: Text(options[i],
                      style: T.labelStrong.copyWith(fontSize: 14, color: i == index ? AppColors.text : AppColors.textSecondary, fontWeight: i == index ? FontWeight.w700 : FontWeight.w500)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool dark;
  final double size;
  final Widget? badge;

  const CircleBtn(this.icon, {super.key, this.onTap, this.dark = false, this.size = 44, this.badge});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: dark ? Colors.white.withValues(alpha: 0.12) : Colors.white,
              shape: BoxShape.circle,
              border: dark ? null : Border.all(color: AppColors.border),
              boxShadow: dark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Icon(icon, size: 21, color: dark ? Colors.white : AppColors.text),
          ),
          if (badge != null) Positioned(right: 2, top: 2, child: badge!),
        ],
      ),
    );
  }
}

class TopBar extends StatelessWidget {
  final String title;
  final bool back;
  final IconData? action;
  final VoidCallback? onAction;
  final bool dark;
  final VoidCallback? onBack;

  const TopBar(this.title, {super.key, this.back = true, this.action, this.onAction, this.dark = false, this.onBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: back ? CircleBtn(Icons.arrow_back, dark: dark, onTap: onBack ?? () => Navigator.of(context).maybePop()) : null,
            ),
            Expanded(
              child: Text(title,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: T.h3.copyWith(fontWeight: FontWeight.w600, color: dark ? Colors.white : AppColors.text)),
            ),
            SizedBox(width: 44, child: action != null ? CircleBtn(action!, dark: dark, onTap: onAction) : null),
          ],
        ),
      ),
    );
  }
}

enum Tone { success, warning, danger, info, neutral, dark }

class ChipTag extends StatelessWidget {
  final String label;
  final Tone tone;
  final bool dot;
  final IconData? icon;

  const ChipTag(this.label, {super.key, this.tone = Tone.neutral, this.dot = true, this.icon});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color dotC;
    switch (tone) {
      case Tone.success:
        bg = AppColors.successSoft;
        fg = AppColors.successText;
        dotC = AppColors.success;
        break;
      case Tone.warning:
        bg = AppColors.warningSoft;
        fg = AppColors.warningText;
        dotC = AppColors.warning;
        break;
      case Tone.danger:
        bg = AppColors.dangerSoft;
        fg = AppColors.dangerText;
        dotC = AppColors.danger;
        break;
      case Tone.info:
        bg = AppColors.primarySoft;
        fg = AppColors.primary;
        dotC = AppColors.primary;
        break;
      case Tone.neutral:
        bg = const Color(0xFFEDF0F5);
        fg = AppColors.textSecondary;
        dotC = AppColors.textMuted;
        break;
      case Tone.dark:
        bg = AppColors.navy;
        fg = Colors.white;
        dotC = AppColors.accent;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 5)] else if (dot) ...[
            Container(width: 6, height: 6, decoration: BoxDecoration(color: dotC, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Text(label, style: T.caption.copyWith(color: fg, fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}

class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final bool border;
  final bool shadow;
  final VoidCallback? onTap;

  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 20, this.color = Colors.white, this.border = false, this.shadow = true, this.onTap});

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: AppColors.border) : null,
        boxShadow: shadow ? [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4))] : null,
      ),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: box);
  }
}

class IconTile extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color bg;
  final Color fg;
  final double radius;

  const IconTile(this.icon, {super.key, this.size = 44, this.bg = AppColors.primarySoft, this.fg = AppColors.primary, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }
}

class AvatarCircle extends StatelessWidget {
  final String initials;
  final double size;

  const AvatarCircle(this.initials, {super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
      child: Text(initials, style: T.labelStrong.copyWith(color: AppColors.primary, fontSize: size * 0.32)),
    );
  }
}

class Overline extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const Overline(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Row(children: [Expanded(child: Text(text.toUpperCase(), style: T.overline)), if (trailing != null) trailing!]),
    );
  }
}

class StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;
  final Color bg;
  final Color labelColor;

  const StatTile(this.value, this.label, {super.key, this.valueColor = AppColors.text, this.bg = AppColors.background, this.labelColor = AppColors.textMuted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: T.h2.copyWith(color: valueColor, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: T.caption.copyWith(color: labelColor)),
        ],
      ),
    );
  }
}

/// White bar fixed to the bottom of a screen (primary action + optional link).
class BottomBar extends StatelessWidget {
  final List<Widget> children;

  const BottomBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.07), blurRadius: 18, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }
}

class LinkRow extends StatelessWidget {
  final String text;
  final String link;
  final VoidCallback onTap;

  const LinkRow(this.text, this.link, {super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text, style: T.label),
          const SizedBox(width: 4),
          GestureDetector(onTap: onTap, child: Text(link, style: T.labelStrong.copyWith(color: AppColors.primary, fontSize: 14))),
        ],
      ),
    );
  }
}

class TabItemData {
  final IconData icon;
  final String label;
  const TabItemData(this.icon, this.label);
}

/// Bottom tab bar used by the passenger and conductor shells.
class AppTabBar extends StatelessWidget {
  final List<TabItemData> items;
  final int index;
  final ValueChanged<int> onTap;

  const AppTabBar({super.key, required this.items, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(items[i].icon, size: 24, color: i == index ? AppColors.primary : AppColors.textMuted),
                        const SizedBox(height: 3),
                        Text(items[i].label,
                            style: T.caption.copyWith(
                                color: i == index ? AppColors.primary : AppColors.textMuted, fontWeight: i == index ? FontWeight.w700 : FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small check box drawn like the Figma Checkbox component.
class CheckBox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const CheckBox({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: value ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: value ? AppColors.primary : AppColors.border, width: 1.5),
        ),
        child: value ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
      ),
    );
  }
}

/// Strength meter under a new password.
class PasswordStrength extends StatelessWidget {
  final String password;

  const PasswordStrength(this.password, {super.key});

  int get score {
    var s = 0;
    if (password.length >= 8) s++;
    if (RegExp(r'[A-Z]').hasMatch(password) && RegExp(r'[a-z]').hasMatch(password)) s++;
    if (RegExp(r'\d').hasMatch(password)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) s++;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final sc = score;
    const labels = ['Too short', 'Weak password', 'Okay password', 'Strong password', 'Very strong'];
    final color = sc >= 3 ? AppColors.success : (sc == 2 ? AppColors.warning : AppColors.danger);
    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          Expanded(child: Container(height: 4, decoration: BoxDecoration(color: i < sc ? color : AppColors.border, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(width: 6),
        ],
        const SizedBox(width: 4),
        SizedBox(width: 104, child: Text(password.isEmpty ? '' : labels[sc], style: T.caption.copyWith(color: color, fontWeight: FontWeight.w600))),
      ],
    );
  }
}

void showToast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));
}
