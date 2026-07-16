import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/echo_colors.dart';
import '../theme/echo_typography.dart';

enum BrandNameSize { compact, display, hero }

/// Styled "Echo" wordmark — Bricolage Grotesque, clean, no effects.
class EchoBrandName extends StatelessWidget {
  const EchoBrandName({
    super.key,
    this.size = BrandNameSize.display,
    this.color,
    this.textAlign,
  });

  final BrandNameSize size;
  final Color? color;
  final TextAlign? textAlign;

  TextStyle get _style => switch (size) {
        BrandNameSize.compact => EchoTypography.brandCompact(color: color),
        BrandNameSize.display => EchoTypography.brandDisplay(color: color),
        BrandNameSize.hero => EchoTypography.brandHero(color: color),
      };

  @override
  Widget build(BuildContext context) {
    return Text(
      'Echo',
      style: _style,
      textAlign: textAlign,
    );
  }
}
