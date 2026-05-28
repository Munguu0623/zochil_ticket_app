import 'package:flutter/material.dart';

abstract final class ZShadows {
  static List<BoxShadow> get card => [
    const BoxShadow(
      color: Color(0x08160E2E),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static List<BoxShadow> cardActive(Color accent) => [
    BoxShadow(
      color: accent.withOpacity(0.13),
      blurRadius: 28,
      offset: const Offset(0, 12),
    ),
  ];

  static List<BoxShadow> button(Color accent) => [
    BoxShadow(
      color: accent.withOpacity(0.25),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get tabBar => [
    const BoxShadow(
      color: Color(0x59160E2E),
      blurRadius: 40,
      offset: Offset(0, 16),
    ),
  ];

  static List<BoxShadow> get sheet => [
    const BoxShadow(
      color: Color(0x1A160E2E),
      blurRadius: 40,
      offset: Offset(0, -10),
    ),
  ];

  static List<BoxShadow> resultIcon(Color accent) => [
    BoxShadow(color: accent.withOpacity(0.18), blurRadius: 0, spreadRadius: 14),
    BoxShadow(color: accent.withOpacity(0.08), blurRadius: 0, spreadRadius: 32),
    BoxShadow(
      color: accent.withOpacity(0.50),
      blurRadius: 60,
      offset: const Offset(0, 20),
    ),
  ];
}
