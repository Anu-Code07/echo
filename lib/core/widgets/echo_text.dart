import 'package:flutter/material.dart';

import '../theme/echo_colors.dart';
import '../theme/echo_typography.dart';

enum EchoTextVariant { hero, display, title, body, caption, button, label }

class EchoText extends StatelessWidget {
  const EchoText(
    this.text, {
    super.key,
    this.variant = EchoTextVariant.body,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final EchoTextVariant variant;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final style = switch (variant) {
      EchoTextVariant.hero => EchoTypography.hero(color: color),
      EchoTextVariant.display => EchoTypography.display(color: color),
      EchoTextVariant.title => EchoTypography.title(color: color),
      EchoTextVariant.body => EchoTypography.body(color: color),
      EchoTextVariant.caption => EchoTypography.caption(color: color),
      EchoTextVariant.button => EchoTypography.button(color: color),
      EchoTextVariant.label => EchoTypography.label(color: color),
    };

    return Text(
      text,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
