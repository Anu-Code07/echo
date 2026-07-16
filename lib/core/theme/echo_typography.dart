import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'echo_colors.dart';

/// Echo typography tokens — Plus Jakarta Sans.
abstract final class EchoTypography {
  static TextStyle get _display => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w800,
        color: EchoColors.ink,
        letterSpacing: -0.9,
        height: 1.1,
      );

  static TextStyle get _body => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w500,
        color: EchoColors.body,
        height: 1.5,
      );

  static TextStyle hero({Color? color}) => _display.copyWith(
        fontSize: 44,
        letterSpacing: -1.4,
        height: 48 / 44,
        color: color,
      );

  static TextStyle display({Color? color}) => _display.copyWith(
        fontSize: 32,
        letterSpacing: -0.9,
        height: 36 / 32,
        color: color,
      );

  static TextStyle title({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 28 / 24,
        color: color ?? EchoColors.ink,
      );

  static TextStyle body({Color? color}) => _body.copyWith(
        fontSize: 16,
        color: color,
      );

  static TextStyle caption({Color? color}) => _body.copyWith(
        fontSize: 13,
        height: 18 / 13,
        color: color ?? EchoColors.mute,
      );

  static TextStyle button({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 24 / 16,
        color: color ?? EchoColors.ink,
      );

  static TextStyle label({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: color ?? EchoColors.ink,
      );

  /// Distinctive wordmark for "Echo" — Bricolage Grotesque, tight & playful.
  static TextStyle brand({Color? color, double? fontSize, FontWeight weight = FontWeight.w800}) {
    final size = fontSize ?? 32;
    return GoogleFonts.bricolageGrotesque(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: -1.8 * (size / 32),
      height: 1.0,
      color: color ?? EchoColors.ink,
    );
  }

  static TextStyle brandHero({Color? color}) => brand(color: color, fontSize: 52, weight: FontWeight.w800);

  static TextStyle brandDisplay({Color? color}) => brand(color: color, fontSize: 32);

  static TextStyle brandCompact({Color? color}) => brand(color: color, fontSize: 22, weight: FontWeight.w700);
}
