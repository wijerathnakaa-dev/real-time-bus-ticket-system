import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';

/// Six code boxes (the Figma OTP Digit component). A hidden text field takes
/// the input so the phone keyboard and SMS autofill work normally.
class OtpField extends StatefulWidget {
  final int length;
  final String initial;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  const OtpField({super.key, this.length = 6, this.initial = '', required this.onChanged, this.autofocus = true});

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  late final TextEditingController _c = TextEditingController(text: widget.initial);
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _c.text;
    return GestureDetector(
      onTap: () => _focus.requestFocus(),
      child: Stack(
        children: [
          Opacity(
            opacity: 0,
            child: SizedBox(
              height: 56,
              child: TextField(
                controller: _c,
                focusNode: _focus,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                maxLength: widget.length,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(counterText: '', border: InputBorder.none),
                onChanged: (v) {
                  setState(() {});
                  widget.onChanged(v);
                },
              ),
            ),
          ),
          IgnorePointer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < widget.length; i++) _box(i < text.length ? text[i] : '', i == text.length && _focus.hasFocus),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(String digit, bool focused) {
    return Container(
      width: 48,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: digit.isEmpty && !focused ? const Color(0xFFF7F8FB) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: focused ? AppColors.primary : AppColors.border, width: focused ? 1.8 : 1.2),
      ),
      child: focused
          ? Container(width: 2, height: 24, color: AppColors.primary)
          : Text(digit, style: T.h2.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}
