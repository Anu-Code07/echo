import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../motion/echo_motion.dart';
import '../theme/echo_colors.dart';
import '../theme/echo_radii.dart';
import '../theme/echo_shadows.dart';
import '../theme/echo_spacing.dart';
import 'echo_text.dart';

enum EchoButtonVariant { primary, secondary, white }

class EchoButton extends StatelessWidget {
  const EchoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = EchoButtonVariant.primary,
    this.loading = false,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final EchoButtonVariant variant;
  final bool loading;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final bg = switch (variant) {
      EchoButtonVariant.primary => EchoColors.hero,
      EchoButtonVariant.secondary => EchoColors.soft,
      EchoButtonVariant.white => EchoColors.canvas,
    };
    final fg = variant == EchoButtonVariant.white ? EchoColors.ink : (variant == EchoButtonVariant.primary ? EchoColors.canvas : EchoColors.ink);

    final child = loading
        ? SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
        : Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: EchoSpacing.xs)],
              EchoText(label, variant: EchoTextVariant.button, color: fg),
            ],
          );

    final button = EchoPressable(
      onTap: loading ? null : onPressed,
      child: AnimatedContainer(
        duration: EchoMotion.fast,
        height: 56,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.xl),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(EchoRadii.pill),
          boxShadow: variant == EchoButtonVariant.primary ? EchoShadows.float : null,
        ),
        child: child,
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class EchoInput extends StatefulWidget {
  const EchoInput({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<EchoInput> createState() => _EchoInputState();
}

class _EchoInputState extends State<EchoInput> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          EchoText(widget.label!, variant: EchoTextVariant.caption, color: EchoColors.ink),
          const SizedBox(height: EchoSpacing.xs),
        ],
        Focus(
          onFocusChange: (v) => setState(() => _focused = v),
          child: AnimatedContainer(
            duration: EchoMotion.fast,
            decoration: BoxDecoration(
              color: EchoColors.soft,
              borderRadius: BorderRadius.circular(EchoRadii.md),
              border: Border.all(color: _focused ? EchoColors.hero : EchoColors.line, width: _focused ? 2 : 1),
            ),
            child: TextField(
              controller: widget.controller,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              autofillHints: widget.autofillHints,
              textInputAction: widget.textInputAction,
              onSubmitted: widget.onSubmitted,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: widget.hint,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ).animate(target: _focused ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.01, 1.01), duration: EchoMotion.fast),
      ],
    );
  }
}
