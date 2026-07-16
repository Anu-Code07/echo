import 'package:flutter/material.dart';

/// Echo brand color tokens — single source of truth.
abstract final class EchoColors {
  // Brand primaries
  static const Color hero = Color(0xFF4F46E5);
  static const Color heroDark = Color(0xFF312E81);
  static const Color heroDeep = Color(0xFF1E1B4B);
  static const Color heroLight = Color(0xFF5A50F6);
  static const Color fab = Color(0xFF6C5CE7);

  // Surfaces
  static const Color canvas = Color(0xFFFFFFFF);
  static const Color soft = Color(0xFFF4F5F0);
  static const Color ink = Color(0xFF0E0F0C);

  // Text
  static const Color body = Color(0xFF454745);
  static const Color mute = Color(0xFF868685);
  static const Color line = Color(0xFFE7E7E1);

  // Bento accent tones
  static const Color yellow = Color(0xFFFFE566);
  static const Color mint = Color(0xFFC8F0A0);
  static const Color pink = Color(0xFFFFB8D0);
  static const Color blue = Color(0xFF7EC8FF);
  static const Color lime = Color(0xFFB8F06A);

  // Mascot
  static const Color mascotOrange = Color(0xFFFF9F5A);

  // Map
  static const Color mapSky = Color(0xFFDFF0FF);
  static const Color mapWater = Color(0xFFCBE7FF);

  static Color toneBackground(EchoTone tone) => switch (tone) {
        EchoTone.yellow => yellow,
        EchoTone.mint => mint,
        EchoTone.pink => pink,
        EchoTone.blue => blue,
        EchoTone.lime => lime,
        EchoTone.hero => hero,
        EchoTone.canvas => canvas,
        EchoTone.soft => soft,
      };
}

enum EchoTone { yellow, mint, pink, blue, lime, hero, canvas, soft }
