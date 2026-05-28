import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract final class ZText {
  // Headline — hero numbers, screen titles
  static TextStyle h1({Color color = ZColors.ink}) => GoogleFonts.onest(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: -0.8,
    height: 1.1,
  );

  static TextStyle h2({Color color = ZColors.ink}) => GoogleFonts.onest(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: -0.6,
    height: 1.15,
  );

  // Card title
  static TextStyle title({Color color = ZColors.ink}) => GoogleFonts.onest(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: -0.3,
  );

  // Body
  static TextStyle body({Color color = ZColors.ink}) => GoogleFonts.onest(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.45,
  );

  static TextStyle bodyMedium({Color color = ZColors.ink}) => GoogleFonts.onest(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: color,
  );

  static TextStyle bodySemibold({Color color = ZColors.ink}) =>
      GoogleFonts.onest(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color,
      );

  // Small / caption
  static TextStyle caption({Color color = ZColors.mute}) => GoogleFonts.onest(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.4,
  );

  // Overline labels (ALL CAPS)
  static TextStyle label({Color color = ZColors.mute}) => GoogleFonts.onest(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 1.0,
  );

  static TextStyle labelSm({Color color = ZColors.mute}) => GoogleFonts.onest(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.6,
  );

  // Pill / badge
  static TextStyle pill({Color color = ZColors.purple}) => GoogleFonts.onest(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.1,
  );

  // Numeric displays (scan counter, stats)
  static TextStyle numeric({Color color = ZColors.ink, double size = 30}) =>
      GoogleFonts.onest(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -1,
        fontFeatures: [FontFeature.tabularFigures()],
      );

  // Ticket / code mono
  static TextStyle code({Color color = ZColors.mute}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 11,
        color: color,
        fontFeatures: [FontFeature.tabularFigures()],
      );

  // Button
  static TextStyle button({Color color = Colors.white}) => GoogleFonts.onest(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: -0.2,
  );

  // Sub-body for event venue, metadata
  static TextStyle sub({Color color = ZColors.mute}) => GoogleFonts.onest(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: color,
  );

  static TextStyle subSemibold({Color color = ZColors.mute}) =>
      GoogleFonts.onest(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color,
      );
}
