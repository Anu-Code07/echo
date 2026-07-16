import 'package:flutter/material.dart';

import 'echo_colors.dart';

/// Echo elevation / shadow tokens.
abstract final class EchoShadows {
  static List<BoxShadow> get card => [
        BoxShadow(
          color: EchoColors.ink.withValues(alpha: 0.08),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get float => [
        BoxShadow(
          color: EchoColors.hero.withValues(alpha: 0.18),
          blurRadius: 40,
          offset: const Offset(0, 18),
        ),
      ];

  static List<BoxShadow> get soft => [
        BoxShadow(
          color: EchoColors.ink.withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];
}
