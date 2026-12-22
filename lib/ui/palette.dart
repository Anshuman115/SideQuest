import 'package:flutter/material.dart';

abstract final class Palette {
  static const lime = Color(0xFFC6F66A);
  static const sky = Color(0xFF9DD8FF);
  static const amber = Color(0xFFFFBF69);
  static const violet = Color(0xFFBBA6FF);
  static const pink = Color(0xFFFF8FAB);
  static const teal = Color(0xFF69E3C5);
  static const paleTeal = Color(0xFF9DEBD7);

  static const background = Color(0xFF101311);
  static const sunken = Color(0xFF151A16);
  static const sheet = Color(0xFF161C18);
  static const surface = Color(0xFF191E1A);
  static const raised = Color(0xFF222A24);
  static const limeSurface = Color(0xFF1D281B);
  static const limeSelected = Color(0xFF26341F);
  static const limeGlow = Color(0xFF23351C);

  /// White at the given strength, for secondary text and hairlines.
  static Color white(double opacity) => Colors.white.withValues(alpha: opacity);
}
