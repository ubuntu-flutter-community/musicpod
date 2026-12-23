import 'package:flutter/material.dart';

import '../../extensions/color_x.dart';

abstract final class AppColors {
  // Brand & Base Surfaces
  static const Color defaultAccent = Color(0xFFed3c63);
  static const Color mobileScaffoldBackground = Color.fromARGB(255, 14, 14, 14);
  static const Color lightBase = Colors.white;

  static final Color darkBaseDesktop = Colors.black.scale(lightness: 0.09);
  static final Color darkBaseMobile = Colors.black.scale(lightness: 0.04);
  static final Color darkMenuBaseDesktop = Colors.black.scale(lightness: 0.07);
  static final Color darkMenuBaseMobile = Colors.black.scale(lightness: 0.08);

  // Dividers
  static const Color yaruFixDarkDivider = Color.fromARGB(19, 255, 255, 255);

  // Semantic Colors
  static const Color success = Color(0xFF0e8420);
  static const Color warning = Color(0xFFf99b11);
  static const Color lightLink = Color(0xFF0073E5);
  static const Color darkLink = Color(0xFF0094FF);

  static const Map<String, Color> _alphabetColors = {
    'A': Colors.red,
    'B': Colors.orange,
    'C': Colors.yellow,
    'D': Colors.green,
    'E': Colors.teal,
    'F': Colors.blue,
    'G': Colors.indigo,
    'H': Colors.purple,
    'I': Colors.pink,
    'J': Colors.deepOrange,
    'K': Colors.deepPurple,
    'L': Colors.cyan,
    'M': Colors.lightGreen,
    'N': Colors.lime,
    'O': Colors.amber,
    'P': Colors.brown,
    'Q': Colors.blueAccent,
    'R': Colors.blueGrey,
    'S': Colors.lightGreenAccent,
    'T': Colors.greenAccent,
    'U': Colors.pinkAccent,
    'V': Colors.purpleAccent,
    'W': Colors.amberAccent,
    'X': Colors.indigoAccent,
    'Y': Colors.cyanAccent,
    'Z': Colors.deepOrangeAccent,
  };

  static Color alphabetColor(
    String text, [
    Color fallbackColor = Colors.black,
  ]) {
    final letter = text.isEmpty ? null : text[0];
    return _alphabetColors[letter?.toUpperCase()] ?? fallbackColor;
  }
}
